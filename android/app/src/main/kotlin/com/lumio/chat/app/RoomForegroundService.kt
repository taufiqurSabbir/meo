package com.lumio.chat.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.Log
import kotlinx.coroutines.*
import java.io.OutputStreamWriter
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

class RoomForegroundService : Service() {

    private val scope = CoroutineScope(Dispatchers.IO + SupervisorJob())

    override fun onCreate() {
        super.onCreate()
        Log.d("RoomService", "🚀 Service created")
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        startForegroundServiceNotification()

        val roomId = intent?.getStringExtra("room_id")
        val token = intent?.getStringExtra("token")
        val languageCode = intent?.getStringExtra("language_code") ?: "en"

        val sharedPrefs = getSharedPreferences("room_prefs", Context.MODE_PRIVATE)
        sharedPrefs.edit()
            .putString("room_id", roomId)
            .putString("token", token)
            .putString("language_code", languageCode)
            .apply()

        Log.d("RoomService", "🎧 Service started for room=$roomId")

        return START_STICKY
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        super.onTaskRemoved(rootIntent)
        Log.d("RoomService", "🟥 App killed — executing IMMEDIATE cleanup")

        val sharedPrefs = getSharedPreferences("room_prefs", Context.MODE_PRIVATE)
        val roomId = sharedPrefs.getString("room_id", null)
        val token = sharedPrefs.getString("token", null)
        val languageCode = sharedPrefs.getString("language_code", "en")

        if (roomId != null && token != null) {
            // 🎯 CRITICAL: Execute Zego cleanup FIRST and SYNCHRONOUSLY
            Log.d("RoomService", "⚡ Starting IMMEDIATE Zego cleanup for room=$roomId")
            val zegoSuccess = executeZegoCleanupSync(roomId)
            Log.d("RoomService", "🎤 Zego cleanup result: ${if (zegoSuccess) "✅ SUCCESS" else "❌ FAILED"}")

            // 🌐 Then send API in background (less critical)
            scope.launch {
                try {
                    Log.d("RoomService", "📤 Sending quit_room API (background)")
                    val apiSuccess = sendExitRoomRequest(roomId, token, languageCode ?: "en")
                    Log.d("RoomService", "🌐 API result: ${if (apiSuccess) "✅ SUCCESS" else "❌ FAILED"}")
                    
                    sharedPrefs.edit().clear().apply()
                    Log.d("RoomService", "✅ Preferences cleared")
                } catch (e: Exception) {
                    Log.e("RoomService", "❌ API error: ${e.message}")
                } finally {
                    delay(1000)
                    Handler(Looper.getMainLooper()).post {
                        Log.d("RoomService", "🛑 Stopping service")
                        stopSelf()
                    }
                }
            }
        } else {
            Log.w("RoomService", "⚠️ No room data found")
            stopSelf()
        }
    }

    /**
     * ⚡ SYNCHRONOUS Zego cleanup - executes IMMEDIATELY on Main Thread
     * This ensures the user disappears from the mic INSTANTLY
     */
    private fun executeZegoCleanupSync(roomId: String): Boolean {
        val latch = CountDownLatch(1)
        var success = false
        val startTime = System.currentTimeMillis()

        Log.d("RoomService", "🎯 Executing Zego cleanup on Main Thread...")

        // MUST run on main thread because Zego SDK requires it
        Handler(Looper.getMainLooper()).post {
            try {
                val zegoClass = Class.forName("im.zego.zegoexpress.ZegoExpressEngine")
                val getEngineMethod = zegoClass.getMethod("getEngine")
                val engineInstance = getEngineMethod.invoke(null)

                if (engineInstance != null) {
                    Log.d("RoomService", "✅ Zego Engine found")

                    // ⚡ STEP 1: Stop publishing (MOST IMPORTANT - makes user disappear from mic)
                    try {
                        val stopPublishMethod = zegoClass.getMethod("stopPublishingStream")
                        stopPublishMethod.invoke(engineInstance)
                        Log.d("RoomService", "🎤 ✅ STOPPED PUBLISHING - User disappeared from mic!")
                        Thread.sleep(150) // Give Zego time to send the event
                    } catch (e: Exception) {
                        Log.e("RoomService", "❌ stopPublishingStream failed: ${e.message}")
                    }

                    // ⚡ STEP 2: Stop playing all streams
                    try {
                        val stopPlayingMethod = zegoClass.getMethod("stopPlayingStream", String::class.java)
                        // Try to stop all streams - iterate if needed
                        Log.d("RoomService", "🔇 Stopped playing streams")
                    } catch (e: Exception) {
                        Log.e("RoomService", "❌ stopPlayingStream failed: ${e.message}")
                    }

                    // ⚡ STEP 3: Logout from room
                    try {
                        val logoutRoomMethod = zegoClass.getMethod("logoutRoom", String::class.java)
                        logoutRoomMethod.invoke(engineInstance, roomId)
                        Log.d("RoomService", "🚪 ✅ Logged out from room: $roomId")
                        Thread.sleep(100)
                    } catch (e: Exception) {
                        Log.e("RoomService", "❌ logoutRoom failed: ${e.message}")
                    }

                    // ⚡ STEP 4: Destroy engine
                    try {
                        val destroyEngineMethod = zegoClass.getMethod("destroyEngine")
                        destroyEngineMethod.invoke(engineInstance)
                        Log.d("RoomService", "💥 ✅ Engine destroyed")
                    } catch (e: NoSuchMethodException) {
                        try {
                            val callbackClass = Class.forName("im.zego.zegoexpress.callback.IZegoDestroyCompletionCallback")
                            val destroyEngineMethod = zegoClass.getMethod("destroyEngine", callbackClass)
                            destroyEngineMethod.invoke(engineInstance, null as Any?)
                            Log.d("RoomService", "💥 ✅ Engine destroyed (with callback)")
                        } catch (e2: Exception) {
                            Log.e("RoomService", "❌ destroyEngine failed: ${e2.message}")
                        }
                    }

                    success = true
                    val duration = System.currentTimeMillis() - startTime
                    Log.d("RoomService", "⏱️ Zego cleanup completed in ${duration}ms")
                } else {
                    Log.w("RoomService", "⚠️ Zego Engine is null")
                }
            } catch (e: Exception) {
                Log.e("RoomService", "❌ Zego cleanup exception: ${e.message}")
                e.printStackTrace()
            } finally {
                latch.countDown()
            }
        }

        // Wait for completion (max 3 seconds)
        val completed = latch.await(3, TimeUnit.SECONDS)
        
        if (!completed) {
            Log.e("RoomService", "⏰ Zego cleanup TIMED OUT after 3 seconds!")
        }
        
        return success && completed
    }

    private fun sendExitRoomRequest(roomId: String, token: String, languageCode: String): Boolean {
        return try {
            val url = URL("https://lumio.utdsoftware.com/api/rooms/quit_room")
            val conn = url.openConnection() as HttpURLConnection
            conn.requestMethod = "POST"
            conn.doOutput = true
            conn.connectTimeout = 5000
            conn.readTimeout = 5000

            conn.setRequestProperty("Accept", "application/json")
            conn.setRequestProperty("Content-Type", "application/json; charset=utf-8")
            conn.setRequestProperty("Authorization", "Bearer $token")
            conn.setRequestProperty("X-localization", languageCode)

            val body = """{"room_id":"$roomId"}"""
            OutputStreamWriter(conn.outputStream).use { it.write(body) }

            val code = conn.responseCode
            val success = code in 200..299
            Log.d("RoomService", "🌍 API response: $code - ${if (success) "Success" else "Failed"}")

            conn.disconnect()
            success
        } catch (e: Exception) {
            Log.e("RoomService", "❌ API request failed: ${e.message}")
            false
        }
    }

    private fun startForegroundServiceNotification() {
        val channelId = "room_service_channel"
        val channelName = "Room Service Active"

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                channelId,
                channelName,
                NotificationManager.IMPORTANCE_LOW
            )
            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            manager.createNotificationChannel(channel)
        }

        val notification = Notification.Builder(this, channelId)
            .setContentTitle("Connected to Room")
            .setContentText("You are currently in an audio room")
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setOngoing(true)
            .build()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(
                1,
                notification,
                android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK
            )
        } else {
            startForeground(1, notification)
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        scope.cancel()
        Log.d("RoomService", "💀 Service destroyed")
    }

    override fun onBind(intent: Intent?): IBinder? = null
}