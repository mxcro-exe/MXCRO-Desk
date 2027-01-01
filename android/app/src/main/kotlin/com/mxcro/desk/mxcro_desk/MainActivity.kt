package com.mxcro.desk.mxcro_desk

import android.app.Activity
import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.MediaRecorder
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.Settings
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.atomic.AtomicInteger

class MainActivity : FlutterActivity() {

    companion object {
        const val STORAGE_CHANNEL = "com.mxcro.desk/storage"
        const val AUDIO_CHANNEL = "com.mxcro.desk/audio"
        const val ALARM_CHANNEL = "com.mxcro.desk/alarm"
        const val TOAST_CHANNEL = "com.mxcro.desk/toast"
        const val OEM_CHANNEL = "com.mxcro.desk/oem"
        const val BIOMETRIC_CHANNEL = "com.mxcro.desk/biometric"
        const val VOICE_CHANNEL = "com.mxcro.desk/voice"
        const val NOTIF_CHANNEL_ID = "mxcro_desk_alarms"
        const val NOTIF_CHANNEL_NAME = "MXCRO Desk Alarms"
        const val PREFS_NAME = "mxcro_alarms"
        private const val REQ_PICK_AUDIO = 4207
        private val notifIdCounter = AtomicInteger(1000)

        fun reschedulePersistedAlarms(context: Context) {
            val prefs = context.getSharedPreferences(PREFS_NAME, MODE_PRIVATE)
            val alarmManager = context.getSystemService(ALARM_SERVICE) as AlarmManager
            val nowMs = System.currentTimeMillis()
            prefs.all.forEach { (key, value) ->
                if (!key.startsWith("alarm_")) return@forEach
                val id = key.removePrefix("alarm_")
                val parts = (value as? String)?.split("|") ?: return@forEach
                if (parts.size < 6) return@forEach
                val title = parts[0]
                val body = parts[1]
                val fireAtMs = parts[2].toLongOrNull() ?: return@forEach
                val alertMode = parts[3]
                val ringtonePath = parts[4]
                val challenge = parts[5]
                if (fireAtMs < nowMs) return@forEach

                val pending = PendingIntent.getBroadcast(
                    context, id.hashCode(),
                    AlarmBroadcastReceiver.buildIntent(
                        context, id, title, body, alertMode, ringtonePath, challenge
                    ),
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarmManager.canScheduleExactAlarms()) {
                    alarmManager.setExactAndAllowWhileIdle(
                        AlarmManager.RTC_WAKEUP, fireAtMs, pending
                    )
                } else {
                    alarmManager.setAndAllowWhileIdle(
                        AlarmManager.RTC_WAKEUP, fireAtMs, pending
                    )
                }
            }
        }

        fun ensureIntegrityJobScheduled(context: Context) {
            val scheduler = context.getSystemService(JOB_SCHEDULER_SERVICE) as JobScheduler
            val jobId = 7102
            if (scheduler.allPendingJobs.any { it.id == jobId }) return
            val info = JobInfo.Builder(
                jobId,
                ComponentName(context, AlarmIntegrityJobService::class.java)
            )
                .setPeriodic(15 * 60_000L)
                .setPersisted(true)
                .build()
            scheduler.schedule(info)
        }
    }

    private var mediaPlayer: MediaPlayer? = null
    private var voiceRecorder: MediaRecorder? = null
    private var pendingAudioPickResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        createNotificationChannel()
        ensureIntegrityJobScheduled(this)

        val messenger = flutterEngine.dartExecutor.binaryMessenger

        MethodChannel(messenger, STORAGE_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getFilesDir" -> result.success(filesDir.absolutePath)
                "ensureSqliteLoaded" -> {
                    try {
                        System.loadLibrary("sqlite3")
                        result.success(true)
                    } catch (t: Throwable) {
                        result.error("SQLITE_LOAD", t.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(messenger, AUDIO_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "playAsset" -> {
                    val asset = call.argument<String>("asset") ?: ""
                    val loop = call.argument<Boolean>("loop") ?: false
                    val volume = (call.argument<Number>("volume")?.toFloat() ?: 0.75f)
                        .coerceIn(0f, 1f)
                    playAssetAudio(asset, loop, volume)
                    result.success(null)
                }
                "playFile" -> {
                    val path = call.argument<String>("path") ?: ""
                    val loop = call.argument<Boolean>("loop") ?: false
                    val volume = (call.argument<Number>("volume")?.toFloat() ?: 0.75f)
                        .coerceIn(0f, 1f)
                    playFileAudio(path, loop, volume)
                    result.success(null)
                }
                "stop" -> {
                    stopAudio()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(messenger, ALARM_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "scheduleAlarm" -> {
                    val id = call.argument<String>("id") ?: ""
                    val title = call.argument<String>("title") ?: ""
                    val body = call.argument<String>("body") ?: ""
                    val fireAtMs = call.argument<Number>("fireAtMs")?.toLong() ?: 0L
                    val alertMode = call.argument<String>("alertMode") ?: "gentle_ping"
                    val ringtonePath = call.argument<String>("ringtonePath") ?: "aurora_chime.wav"
                    val challenge = call.argument<String>("challenge") ?: "none"

                    scheduleExactAlarm(id, title, body, fireAtMs, alertMode, ringtonePath, challenge)
                    result.success(null)
                }
                "scheduleApproximate" -> {
                    val id = call.argument<String>("id") ?: ""
                    val title = call.argument<String>("title") ?: ""
                    val body = call.argument<String>("body") ?: ""
                    val fireAtMs = call.argument<Number>("fireAtMs")?.toLong() ?: 0L
                    scheduleApproximateAlarm(id, title, body, fireAtMs)
                    result.success(null)
                }
                "cancelAlarm" -> {
                    val id = call.argument<String>("id") ?: ""
                    cancelAlarm(id)
                    result.success(null)
                }
                "showNotification" -> {
                    val id = call.argument<String>("id") ?: ""
                    val title = call.argument<String>("title") ?: ""
                    val body = call.argument<String>("body") ?: ""
                    val alertMode = call.argument<String>("alertMode") ?: "gentle_ping"
                    showAlarmNotification(id, title, body, alertMode)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(messenger, OEM_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getOemDiagnostics" -> {
                    val alarmManager = getSystemService(ALARM_SERVICE) as AlarmManager
                    val pm = getSystemService(POWER_SERVICE) as PowerManager
                    val exact = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                        alarmManager.canScheduleExactAlarms()
                    } else true
                    val ignoring = pm.isIgnoringBatteryOptimizations(packageName)
                    result.success(
                        mapOf(
                            "manufacturer" to (Build.MANUFACTURER ?: "Android"),
                            "brand" to (Build.BRAND ?: "Android"),
                            "sdkInt" to Build.VERSION.SDK_INT,
                            "canScheduleExactAlarms" to exact,
                            "isIgnoringBatteryOptimizations" to ignoring
                        )
                    )
                }
                "openExactAlarmSettings" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                        startActivitySafe(
                            Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM).apply {
                                data = Uri.parse("package:$packageName")
                            }
                        )
                    } else {
                        openAppDetails()
                    }
                    result.success(null)
                }
                "openBatteryOptimizationSettings" -> {
                    val launched = startActivitySafe(
                        Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                            data = Uri.parse("package:$packageName")
                        }
                    )
                    if (!launched) openAppDetails()
                    result.success(null)
                }
                "openAutostartSettings" -> {
                    openVendorAutostart()
                    result.success(null)
                }
                "pickAudioFile" -> {
                    pendingAudioPickResult = result
                    val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "audio/*"
                    }
                    startActivityForResult(intent, REQ_PICK_AUDIO)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(messenger, TOAST_CHANNEL).setMethodCallHandler { _, result ->
            result.success(null)
        }

        MethodChannel(messenger, BIOMETRIC_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "authenticate") {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                    val prompt = android.hardware.biometrics.BiometricPrompt.Builder(this)
                        .setTitle("Unlock MXCRO Vault")
                        .setSubtitle(call.argument<String>("reason") ?: "Authenticate to access Vault")
                        .setNegativeButton("Use PIN", mainExecutor) { _, _ ->
                            result.success(false)
                        }
                        .build()
                    prompt.authenticate(
                        android.os.CancellationSignal(),
                        mainExecutor,
                        object : android.hardware.biometrics.BiometricPrompt.AuthenticationCallback() {
                            override fun onAuthenticationSucceeded(res: android.hardware.biometrics.BiometricPrompt.AuthenticationResult?) {
                                result.success(true)
                            }
                            override fun onAuthenticationError(errorCode: Int, errString: CharSequence?) {
                                result.success(false)
                            }
                            override fun onAuthenticationFailed() {}
                        }
                    )
                } else {
                    result.success(false)
                }
            } else {
                result.notImplemented()
            }
        }

        MethodChannel(messenger, VOICE_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startRecording" -> {
                    if (checkSelfPermission(android.Manifest.permission.RECORD_AUDIO) !=
                        android.content.pm.PackageManager.PERMISSION_GRANTED
                    ) {
                        requestPermissions(arrayOf(android.Manifest.permission.RECORD_AUDIO), 4208)
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    val outPath = call.argument<String>("outPath")
                        ?: File(filesDir, "voice_memos/memo_${System.currentTimeMillis()}.m4a")
                            .apply { parentFile?.mkdirs() }.absolutePath
                    try {
                        voiceRecorder?.release()
                        val mr = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                            MediaRecorder(this)
                        } else {
                            @Suppress("DEPRECATION")
                            MediaRecorder()
                        }
                        mr.setAudioSource(MediaRecorder.AudioSource.MIC)
                        mr.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
                        mr.setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
                        mr.setOutputFile(outPath)
                        mr.prepare()
                        mr.start()
                        voiceRecorder = mr
                        result.success(true)
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }
                "stopRecording" -> {
                    try {
                        voiceRecorder?.stop()
                        voiceRecorder?.release()
                        voiceRecorder = null
                        result.success(true)
                    } catch (_: Exception) {
                        voiceRecorder?.release()
                        voiceRecorder = null
                        result.success(false)
                    }
                }
                "playAudio" -> {
                    val path = call.argument<String>("path") ?: ""
                    if (path.isEmpty()) {
                        result.success(false)
                    } else {
                        playFileAudio(path, false, 0.9f)
                        result.success(true)
                    }
                }
                "stopAudio" -> {
                    stopAudio()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == REQ_PICK_AUDIO) {
            val cb = pendingAudioPickResult
            pendingAudioPickResult = null
            if (cb == null) return
            if (resultCode != Activity.RESULT_OK || data?.data == null) {
                cb.success(null)
                return
            }
            try {
                val uri = data.data!!
                val tonesDir = File(filesDir, "custom_tones").apply { mkdirs() }
                val dest = File(tonesDir, "custom_${System.currentTimeMillis()}.audio")
                contentResolver.openInputStream(uri)?.use { input ->
                    dest.outputStream().use { output -> input.copyTo(output) }
                }
                cb.success(dest.absolutePath)
            } catch (e: Exception) {
                cb.error("AUDIO_PICK", e.message, null)
            }
        }
    }

    private fun startActivitySafe(intent: Intent): Boolean {
        return try {
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun openAppDetails() {
        startActivitySafe(
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                data = Uri.parse("package:$packageName")
            }
        )
    }

    private fun openVendorAutostart() {
        val candidates = listOf(
            ComponentName("com.miui.securitycenter", "com.miui.permcenter.autostart.AutoStartManagementActivity"),
            ComponentName("com.coloros.safecenter", "com.coloros.safecenter.permission.startup.StartupAppListActivity"),
            ComponentName("com.oplus.safecenter", "com.oplus.safecenter.permission.startup.StartupAppListActivity"),
            ComponentName("com.iqoo.secure", "com.iqoo.secure.ui.phoneoptimize.BgStartUpManager"),
            ComponentName("com.vivo.permissionmanager", "com.vivo.permissionmanager.activity.BgStartUpManagerActivity"),
            ComponentName("com.samsung.android.lool", "com.samsung.android.sm.battery.ui.BatteryActivity")
        )
        for (cn in candidates) {
            if (startActivitySafe(Intent().setComponent(cn))) return
        }
        openAppDetails()
    }

    private fun scheduleExactAlarm(
        id: String, title: String, body: String,
        fireAtMs: Long, alertMode: String, ringtonePath: String, challenge: String
    ) {
        val alarmManager = getSystemService(ALARM_SERVICE) as AlarmManager
        val intent = AlarmBroadcastReceiver.buildIntent(
            this, id, title, body, alertMode, ringtonePath, challenge
        )
        val pending = PendingIntent.getBroadcast(
            this, id.hashCode(), intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        getSharedPreferences(PREFS_NAME, MODE_PRIVATE).edit()
            .putString("alarm_$id", "$title|$body|$fireAtMs|$alertMode|$ringtonePath|$challenge")
            .apply()

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                if (alarmManager.canScheduleExactAlarms()) {
                    alarmManager.setExactAndAllowWhileIdle(
                        AlarmManager.RTC_WAKEUP, fireAtMs, pending
                    )
                } else {
                    alarmManager.setAndAllowWhileIdle(
                        AlarmManager.RTC_WAKEUP, fireAtMs, pending
                    )
                }
            } else {
                alarmManager.setExactAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP, fireAtMs, pending
                )
            }
        } catch (_: SecurityException) {
            alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, fireAtMs, pending)
        }
    }

    private fun scheduleApproximateAlarm(id: String, title: String, body: String, fireAtMs: Long) {
        val alarmManager = getSystemService(ALARM_SERVICE) as AlarmManager
        val intent = AlarmBroadcastReceiver.buildIntent(
            this, id, title, body, "gentle_ping", "aurora_chime.wav", "none"
        )
        val pending = PendingIntent.getBroadcast(
            this, id.hashCode(), intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, fireAtMs, pending)
    }

    private fun cancelAlarm(id: String) {
        val alarmManager = getSystemService(ALARM_SERVICE) as AlarmManager
        val intent = Intent(this, AlarmBroadcastReceiver::class.java)
        val pending = PendingIntent.getBroadcast(
            this, id.hashCode(), intent,
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE
        )
        pending?.let { alarmManager.cancel(it) }
        getSharedPreferences(PREFS_NAME, MODE_PRIVATE).edit()
            .remove("alarm_$id").apply()
    }

    private fun showAlarmNotification(
        id: String, title: String, body: String, alertMode: String
    ) {
        val notifId = notifIdCounter.incrementAndGet()

        val doneIntent = PendingIntent.getBroadcast(
            this, notifId * 100,
            Intent(this, AlarmActionReceiver::class.java).apply {
                action = "MARK_DONE"; putExtra("alarm_id", id)
            },
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        val snooze5Intent = PendingIntent.getBroadcast(
            this, notifId * 100 + 1,
            Intent(this, AlarmActionReceiver::class.java).apply {
                action = "SNOOZE_5"; putExtra("alarm_id", id)
            },
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        val notification = NotificationCompat.Builder(this, NOTIF_CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
            .setContentTitle(title)
            .setContentText(body.ifEmpty { "Tap to open MXCRO Desk" })
            .setPriority(
                if (alertMode == "persistent_alarm")
                    NotificationCompat.PRIORITY_MAX
                else
                    NotificationCompat.PRIORITY_HIGH
            )
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setAutoCancel(true)
            .addAction(android.R.drawable.ic_menu_close_clear_cancel, "Mark Done", doneIntent)
            .addAction(android.R.drawable.ic_menu_recent_history, "Snooze 5m", snooze5Intent)
            .build()

        NotificationManagerCompat.from(this).notify(notifId, notification)
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                NOTIF_CHANNEL_ID,
                NOTIF_CHANNEL_NAME,
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "MXCRO Desk task reminders and alarms"
                setShowBadge(true)
                val attrs = AudioAttributes.Builder()
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .setUsage(AudioAttributes.USAGE_ALARM)
                    .build()
                setSound(null, attrs)
                enableVibration(true)
                vibrationPattern = longArrayOf(0, 300, 100, 300)
            }
            val manager = getSystemService(NotificationManager::class.java)
            manager.createNotificationChannel(channel)
        }
    }

    private fun playAssetAudio(assetPath: String, loop: Boolean, volume: Float) {
        try {
            stopAudio()
            val normalized = if (assetPath.startsWith("flutter_assets/")) {
                assetPath
            } else {
                val rel = if (assetPath.startsWith("assets/")) assetPath else "assets/$assetPath"
                "flutter_assets/$rel"
            }
            val afd = assets.openFd(normalized)
            mediaPlayer = MediaPlayer().apply {
                setAudioAttributes(
                    AudioAttributes.Builder()
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .setUsage(AudioAttributes.USAGE_ALARM)
                        .build()
                )
                setDataSource(afd.fileDescriptor, afd.startOffset, afd.length)
                afd.close()
                isLooping = loop
                setVolume(volume, volume)
                prepare()
                start()
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    private fun playFileAudio(filePath: String, loop: Boolean, volume: Float) {
        try {
            stopAudio()
            mediaPlayer = MediaPlayer().apply {
                setAudioAttributes(
                    AudioAttributes.Builder()
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .setUsage(AudioAttributes.USAGE_ALARM)
                        .build()
                )
                setDataSource(filePath)
                isLooping = loop
                setVolume(volume, volume)
                prepare()
                start()
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    private fun stopAudio() {
        mediaPlayer?.apply {
            if (isPlaying) stop()
            release()
        }
        mediaPlayer = null
    }

    override fun onDestroy() {
        try {
            voiceRecorder?.release()
        } catch (_: Exception) {}
        voiceRecorder = null
        stopAudio()
        super.onDestroy()
    }
}

class AlarmIntegrityJobService : JobService() {
    override fun onStartJob(params: JobParameters?): Boolean {
        MainActivity.reschedulePersistedAlarms(this)
        return false
    }

    override fun onStopJob(params: JobParameters?): Boolean = false
}

class AlarmBroadcastReceiver : BroadcastReceiver() {

    companion object {
        fun buildIntent(
            context: Context, id: String, title: String, body: String,
            alertMode: String, ringtonePath: String, challenge: String
        ): Intent {
            return Intent(context, AlarmBroadcastReceiver::class.java).apply {
                putExtra("alarm_id", id)
                putExtra("title", title)
                putExtra("body", body)
                putExtra("alertMode", alertMode)
                putExtra("ringtonePath", ringtonePath)
                putExtra("challenge", challenge)
            }
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getStringExtra("alarm_id") ?: return
        val title = intent.getStringExtra("title") ?: "MXCRO Desk"
        val body = intent.getStringExtra("body") ?: ""
        val alertMode = intent.getStringExtra("alertMode") ?: "gentle_ping"
        val ringtonePath = intent.getStringExtra("ringtonePath") ?: "aurora_chime.wav"

        val pm = context.getSystemService(Context.POWER_SERVICE) as PowerManager
        val wl = pm.newWakeLock(
            PowerManager.PARTIAL_WAKE_LOCK or PowerManager.ACQUIRE_CAUSES_WAKEUP,
            "mxcro_desk:alarm_wakelock"
        )
        wl.acquire(10_000L)

        showNotification(context, id, title, body, alertMode)
        playAudio(context, ringtonePath, alertMode == "persistent_alarm")

        if (wl.isHeld) wl.release()
    }

    private fun showNotification(
        context: Context, id: String, title: String, body: String, alertMode: String
    ) {
        val notifId = id.hashCode().and(0x7FFFFFFF)

        val doneIntent = PendingIntent.getBroadcast(
            context, notifId * 10,
            Intent(context, AlarmActionReceiver::class.java).apply {
                action = "MARK_DONE"; putExtra("alarm_id", id)
            },
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
        val snooze5 = PendingIntent.getBroadcast(
            context, notifId * 10 + 1,
            Intent(context, AlarmActionReceiver::class.java).apply {
                action = "SNOOZE_5"; putExtra("alarm_id", id)
            },
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
        val snooze15 = PendingIntent.getBroadcast(
            context, notifId * 10 + 2,
            Intent(context, AlarmActionReceiver::class.java).apply {
                action = "SNOOZE_15"; putExtra("alarm_id", id)
            },
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        val notification = NotificationCompat.Builder(context, MainActivity.NOTIF_CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
            .setContentTitle(title)
            .setContentText(body.ifEmpty { "Tap to open MXCRO Desk" })
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setAutoCancel(false)
            .setOngoing(alertMode == "persistent_alarm")
            .addAction(0, "Mark Done", doneIntent)
            .addAction(0, "Snooze 5m", snooze5)
            .addAction(0, "Snooze 15m", snooze15)
            .build()

        NotificationManagerCompat.from(context).notify(notifId, notification)
    }

    private fun playAudio(context: Context, path: String, loop: Boolean) {
        try {
            val mp = MediaPlayer().apply {
                setAudioAttributes(
                    AudioAttributes.Builder()
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .setUsage(AudioAttributes.USAGE_ALARM)
                        .build()
                )
                if (path.startsWith("/")) {
                    setDataSource(path)
                } else {
                    val rel = if (path.startsWith("assets/")) path else "assets/audio/$path"
                    val afd = context.assets.openFd("flutter_assets/$rel")
                    setDataSource(afd.fileDescriptor, afd.startOffset, afd.length)
                    afd.close()
                }
                isLooping = loop
                prepare()
                start()
            }
            if (!loop) {
                Handler(Looper.getMainLooper()).postDelayed({
                    try {
                        if (mp.isPlaying) mp.stop()
                        mp.release()
                    } catch (_: Exception) {}
                }, 30_000)
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
}

class AlarmActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED -> {
                MainActivity.reschedulePersistedAlarms(context)
                MainActivity.ensureIntegrityJobScheduled(context)
            }
            "MARK_DONE" -> {
                val id = intent.getStringExtra("alarm_id") ?: return
                context.getSharedPreferences(MainActivity.PREFS_NAME, Context.MODE_PRIVATE)
                    .edit().remove("alarm_$id").apply()
                val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                nm.cancel(id.hashCode().and(0x7FFFFFFF))
            }
            "SNOOZE_5" -> snooze(context, intent, 5)
            "SNOOZE_15" -> snooze(context, intent, 15)
        }
    }

    private fun snooze(context: Context, intent: Intent, minutes: Int) {
        val id = intent.getStringExtra("alarm_id") ?: return
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        nm.cancel(id.hashCode().and(0x7FFFFFFF))

        val newFireAt = System.currentTimeMillis() + minutes * 60_000L
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val prefs = context.getSharedPreferences(MainActivity.PREFS_NAME, Context.MODE_PRIVATE)
        val saved = prefs.getString("alarm_$id", null)?.split("|") ?: return
        if (saved.size < 6) return
        val title = saved[0]
        val body = saved[1]
        val alertMode = saved[3]
        val ringtonePath = saved[4]
        val challenge = saved[5]
        prefs.edit().putString(
            "alarm_$id",
            "$title|$body|$newFireAt|$alertMode|$ringtonePath|$challenge"
        ).apply()
        val pending = PendingIntent.getBroadcast(
            context, id.hashCode(),
            AlarmBroadcastReceiver.buildIntent(
                context, id, title, body, alertMode, ringtonePath, challenge
            ),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarmManager.canScheduleExactAlarms()) {
            alarmManager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, newFireAt, pending)
        } else {
            alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, newFireAt, pending)
        }
    }
}
