package com.lumio.chat.app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.IBinder
import android.content.BroadcastReceiver
import android.content.IntentFilter
import android.content.Context
import androidx.core.app.NotificationCompat
import im.zego.zego_express_engine.internal.ZegoExpressEngineEventHandler
import im.zego.zegoexpress.ZegoExpressEngine
import com.lumio.chat.app.R

class ForegroundService : Service() {

    private val CHANNEL_ID = "channel"
    private val CHANNEL_NAME = "channel name"
    private val CHANNEL_DESC = "channel desc"

    private val receiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            intent?.let {
                if (it.action == ACTION_HIDE_NOTIFICATION) {
                    stopForeground(true)
                    stopSelf()
                }
            }
        }
    }

    override fun onCreate() {
        super.onCreate()
    }

    override fun onBind(intent: Intent): IBinder? {
        return null
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val filter = IntentFilter(ACTION_HIDE_NOTIFICATION)
        try {
            registerReceiver(receiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } catch (e: Exception) {
            // For older devices fallback
            registerReceiver(receiver, filter)
        }

        val notificationTitle = intent?.getStringExtra("notification-title") ?: "Live Voice Room 🔥"
        val notificationDes = intent?.getStringExtra("notification-des") ?: "Tap to return to the app"

        createNotificationChannel()

        val launcher = launcherActivity
        val appIntent: Intent = if (launcher.isNotEmpty()) {
            try {
                Intent(this, Class.forName(launcher))
            } catch (e: Exception) {
                packageManager.getLaunchIntentForPackage(packageName) ?: Intent()
            }
        } else {
            packageManager.getLaunchIntentForPackage(packageName) ?: Intent()
        }

        appIntent.action = Intent.ACTION_MAIN
        appIntent.addCategory(Intent.CATEGORY_LAUNCHER)

        val pendingIntent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.getActivity(
                this, 0, appIntent,
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
            )
        } else {
            PendingIntent.getActivity(this, 0, appIntent, PendingIntent.FLAG_UPDATE_CURRENT)
        }

        val context = applicationContext
        val appInfo = context.packageManager.getApplicationInfo(context.packageName, PackageManager.GET_META_DATA)
        val applicationName = appInfo.labelRes
        val appName = if (applicationName != 0) {
            context.getString(applicationName)
        } else {
            appInfo.nonLocalizedLabel.toString()
        }

        val builder = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(notificationTitle)
            .setContentText(notificationDes)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .setAutoCancel(true)

        startForeground(ID, builder.build())
        return START_STICKY
    }


    val launcherActivity: String
        get() {
            val intent = Intent(Intent.ACTION_MAIN, null)
            intent.addCategory(Intent.CATEGORY_LAUNCHER)
            intent.setPackage(packageName)
            val pm = application.packageManager
            val info = pm.queryIntentActivities(intent, 0)
            return if (info.isNullOrEmpty()) {
                ""
            } else {
                info[0].activityInfo.name
            }
        }

    override fun onDestroy() {
        stopForeground(true)
        unregisterReceiver(receiver)
        stopSelf()
        super.onDestroy()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val name: CharSequence = CHANNEL_NAME
            val description = CHANNEL_DESC
            val importance = NotificationManager.IMPORTANCE_HIGH
            val channel = NotificationChannel(CHANNEL_ID, name, importance)
            channel.description = description
            channel.setSound(null, null)
            channel.enableVibration(false)
            val notificationManager = getSystemService(NotificationManager::class.java)
            notificationManager.createNotificationChannel(channel)
        }
    }

    companion object {
        private const val ID = 65532
        const val ACTION_HIDE_NOTIFICATION = "com.lumio.chat.app.ACTION_HIDE_NOTIFICATION"
    }
}