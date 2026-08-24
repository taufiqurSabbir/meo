package com.lumio.chat.app

import android.app.Activity
import android.app.ActivityManager
import android.app.PictureInPictureParams
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import android.util.Log
import android.util.Rational
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors
import com.lumio.chat.app.ForegroundService 
import com.lumio.chat.app.ForegroundService.Companion.ACTION_HIDE_NOTIFICATION

class MainActivity : FlutterActivity() {

    private val MEMORY_CHANNEL = "device_memory_channel"
    private val BACKGROUND_SERVICE_CHANNEL = "background_service"
    private val PIP_CHANNEL = "pip_channel"
    private val ROOM_SERVICE_CHANNEL = "room_service_channel"

    // 🔵 File Picker Channel
    private val FILE_PICKER_CHANNEL = "file_picker_channel"
    private val PICK_FILE_REQUEST = 1001
    private var pendingFilePickerResult: MethodChannel.Result? = null

    private val executor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    private var shouldEnterPipOnLeave = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // ===============================
        // 🧠 Memory Channel
        // ===============================
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, MEMORY_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "getAvailableMemory") {
                    executor.execute {
                        try {
                            val memoryMB = getAvailableMemoryInMB()
                            mainHandler.post { result.success(memoryMB) }
                        } catch (e: Exception) {
                            mainHandler.post {
                                result.error("ERROR", "Failed: ${e.message}", null)
                            }
                        }
                    }
                } else result.notImplemented()
            }

        // ===============================
        // ⚙️ Background Service Channel
        // ===============================
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BACKGROUND_SERVICE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "startService" -> {
                        val title = call.argument<String>("notification-title")
                        val des = call.argument<String>("notification-des")
                        val intent = Intent(this, ForegroundService::class.java)
                        intent.putExtra("notification-title", title)
                        intent.putExtra("notification-des", des)
                        startService(intent)
                        result.success("Started!")
                    }

                    "hideNotification" -> {
                        val intent = Intent(ForegroundService.ACTION_HIDE_NOTIFICATION)
                        sendBroadcast(intent)
                        result.success("Notification Hidden")
                    }

                    "stopService" -> {
                        stopService(Intent(this, ForegroundService::class.java))
                        result.success("Stopped!")
                    }

                    else -> result.notImplemented()
                }
            }

        // ===============================
        // 🎬 PiP Channel
        // ===============================
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PIP_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "enterPiP" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            try {
                                val ratio = call.argument<Double>("aspectRatio") ?: 16.0 / 9.0
                                val ok = enterPipMode(ratio)
                                result.success(ok)
                            } catch (e: Exception) {
                                result.error("PIP_ERROR", e.message, null)
                            }
                        } else result.error("UNSUPPORTED", "PiP not supported", null)
                    }

                    "enableAutoPiP" -> {
                        shouldEnterPipOnLeave = call.argument<Boolean>("enable") ?: true
                        result.success(shouldEnterPipOnLeave)
                    }

                    "exitPiP" -> {
                        try {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && isInPictureInPictureMode)
                                moveTaskToFront()
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("PIP_ERROR", e.message, null)
                        }
                    }

                    "isPiPSupported" -> {
                        val supported =
                            Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
                                    packageManager.hasSystemFeature(
                                        android.content.pm.PackageManager.FEATURE_PICTURE_IN_PICTURE
                                    )
                        result.success(supported)
                    }

                    else -> result.notImplemented()
                }
            }

        // ===============================
        // 🎧 Room Service Channel
        // ===============================
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ROOM_SERVICE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "startRoomService" -> {
                        val roomId = call.argument<String>("room_id")
                        val token = call.argument<String>("token")
                        val lang = call.argument<String>("language_code") ?: "en"

                        if (roomId != null && token != null) {
                            startRoomService(roomId, token, lang)
                            result.success("Service Started")
                        } else {
                            result.error("INVALID_ARGS", "Missing args", null)
                        }
                    }

                    "stopRoomService" -> {
                        stopRoomService()
                        result.success("Stopped")
                    }

                    else -> result.notImplemented()
                }
            }

        // ===============================
        // 📁 File Picker Channel
        // ===============================
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, FILE_PICKER_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "pickFile") {
                    pendingFilePickerResult = result
                    val intent = Intent(Intent.ACTION_PICK)
                    intent.type = "image/*"
                    intent.putExtra(Intent.EXTRA_ALLOW_MULTIPLE, false)
                    startActivityForResult(intent, PICK_FILE_REQUEST)
                } else {
                    result.notImplemented()
                }
            }
    }

    // ===============================
    // 📁 File Picker Result Handler
    // ===============================
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)

        if (requestCode == PICK_FILE_REQUEST) {
            if (resultCode == Activity.RESULT_OK && data != null) {
                val uri: Uri? = data.data
                pendingFilePickerResult?.success(uri?.toString())
            } else {
                pendingFilePickerResult?.success(null)
            }
            pendingFilePickerResult = null
        }
    }

    // ==================================
    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        if (shouldEnterPipOnLeave && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
            enterPipMode(16.0 / 9.0)
    }

    private fun enterPipMode(ratio: Double): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            try {
                val r = Rational((ratio * 100).toInt(), 100)
                val params = PictureInPictureParams.Builder()
                    .setAspectRatio(r)
                    .build()
                enterPictureInPictureMode(params)
            } catch (_: Exception) {
                false
            }
        } else false
    }

    private fun moveTaskToFront() {
        val intent = Intent(this, MainActivity::class.java)
        intent.flags = Intent.FLAG_ACTIVITY_REORDER_TO_FRONT
        startActivity(intent)
    }

    private fun getAvailableMemoryInMB(): Int {
        val mgr = getSystemService(ACTIVITY_SERVICE) as ActivityManager
        val info = ActivityManager.MemoryInfo()
        mgr.getMemoryInfo(info)
        return (info.availMem / 1024 / 1024).toInt()
    }

    private fun startRoomService(roomId: String, token: String, lang: String) {
        val prefs = getSharedPreferences("room_prefs", Context.MODE_PRIVATE)
        prefs.edit().putString("room_id", roomId)
            .putString("token", token)
            .putString("language_code", lang)
            .apply()

        val intent = Intent(this, RoomForegroundService::class.java)
        intent.putExtra("room_id", roomId)
        intent.putExtra("token", token)
        intent.putExtra("language_code", lang)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
            startForegroundService(intent)
        else startService(intent)
    }

    private fun stopRoomService() {
        getSharedPreferences("room_prefs", Context.MODE_PRIVATE)
            .edit().clear().apply()
        stopService(Intent(this, RoomForegroundService::class.java))
    }

    override fun onDestroy() {
        super.onDestroy()
        stopService(Intent(this, ForegroundService::class.java))
    }
}
