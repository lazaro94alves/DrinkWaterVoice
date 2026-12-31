package com.lazaro.drinkwatervoice

import android.content.Context
import android.content.Intent
import android.database.ContentObserver
import android.media.AudioManager
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val channelName = "com.lazaro.drinkwatervoice/native"
    private var methodChannel: MethodChannel? = null
    private var volumeObserver: ContentObserver? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        WaterSoundEngine.applySmartMaxVolume(this)
    }

    override fun onResume() {
        super.onResume()
        val level = WaterSoundEngine.applySmartMaxVolume(this)
        methodChannel?.invokeMethod("onSystemVolumeChanged", level.toDouble())
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val ch = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
        methodChannel = ch

        volumeObserver = object : ContentObserver(Handler(Looper.getMainLooper())) {
            override fun onChange(selfChange: Boolean) {
                val am = getSystemService(Context.AUDIO_SERVICE) as AudioManager
                val max = am.getStreamMaxVolume(AudioManager.STREAM_MUSIC).coerceAtLeast(1)
                val cur = am.getStreamVolume(AudioManager.STREAM_MUSIC)
                ch.invokeMethod("onSystemVolumeChanged", (cur.toFloat() / max.toFloat()).toDouble())
            }
        }
        contentResolver.registerContentObserver(Settings.System.CONTENT_URI, true, volumeObserver!!)

        ch.setMethodCallHandler { call, result ->
            when (call.method) {
                "applySmartMaxVolume" -> {
                    val lvl = WaterSoundEngine.applySmartMaxVolume(this)
                    result.success(lvl.toDouble())
                }
                "setMediaVolume" -> {
                    val level = (call.argument<Double>("level") ?: 1.0).coerceIn(0.0, 1.0)
                    val am = getSystemService(Context.AUDIO_SERVICE) as AudioManager
                    val max = am.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
                    am.setStreamVolume(AudioManager.STREAM_MUSIC, (level * max).toInt(), 0)
                    result.success(true)
                }
                "hasInternet" -> {
                    val cm = getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
                    val net = cm.activeNetwork
                    val caps = if (net != null) cm.getNetworkCapabilities(net) else null
                    val ok = caps?.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) == true
                    result.success(ok)
                }
                "isBatteryUnrestricted" -> {
                    val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
                    result.success(pm.isIgnoringBatteryOptimizations(packageName))
                }
                "requestBatteryUnrestricted" -> {
                    try {
                        val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                            data = Uri.parse("package:$packageName")
                        }
                        startActivity(intent)
                    } catch (_: Exception) {
                        startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
                    }
                    result.success(true)
                }
                "scheduleWaterAlarms" -> {
                    val times = call.argument<List<String>>("times") ?: emptyList()
                    val daysCount = call.argument<Int>("daysCount") ?: 1
                    val userName = call.argument<String>("userName") ?: "Friend"
                    val voiceLang = call.argument<String>("voiceLang") ?: "en-US"
                    val appLang = call.argument<String>("appLang") ?: "en"
                    val stopBtnLabel = call.argument<String>("stopBtnLabel") ?: "Turn Off Alarm"
                    val ringingTitle = call.argument<String>("ringingTitle") ?: "Drink Water Voice Alarm"
                    val expiredTitle = call.argument<String>("expiredTitle") ?: "Drink Water Voice Alarm"
                    val expiredBody = call.argument<String>("expiredBody") ?: ""
                    val lastTs = WaterAlarmReceiver.scheduleSequence(
                        this,
                        times,
                        daysCount,
                        userName,
                        voiceLang,
                        appLang,
                        stopBtnLabel,
                        ringingTitle,
                        expiredTitle,
                        expiredBody
                    )
                    result.success(lastTs)
                }
                "cancelAllAlarms" -> {
                    WaterAlarmReceiver.cancelAllScheduled(this)
                    val stopIntent = Intent(this, WaterAlarmService::class.java).apply {
                        action = WaterAlarmService.ACTION_STOP_THIS_ALARM
                    }
                    try { startService(stopIntent) } catch (_: Exception) {}
                    result.success(true)
                }
                "getCycleState" -> {
                    val prefs = getSharedPreferences(WaterAlarmReceiver.PREFS_NAME, Context.MODE_PRIVATE)
                    val lastTs = prefs.getLong("last_alarm_ts", 0L)
                    val now = System.currentTimeMillis()
                    val active = prefs.getBoolean("cycle_active", false) && lastTs > now
                    if (!active && lastTs > 0L && now >= lastTs) {
                        prefs.edit().putBoolean("cycle_active", false).apply()
                    }
                    val csv = prefs.getString("timestamps_csv", "") ?: ""
                    val nextTs = csv.split(",")
                        .mapNotNull { it.toLongOrNull() }
                        .firstOrNull { it > now } ?: 0L
                    result.success(
                        mapOf(
                            "active" to active,
                            "lastAlarmTs" to lastTs,
                            "nextAlarmTs" to nextTs,
                            "hadPreviousCycle" to (lastTs > 0L)
                        )
                    )
                }
                "testAlarmOnce" -> {
                    val userName = call.argument<String>("userName") ?: "Friend"
                    val voiceLang = call.argument<String>("voiceLang") ?: "en-US"
                    val stopBtnLabel = call.argument<String>("stopBtnLabel") ?: "Turn Off Alarm"
                    val ringingTitle = call.argument<String>("ringingTitle") ?: "Drink Water Voice Alarm"
                    val prefs = getSharedPreferences(WaterAlarmReceiver.PREFS_NAME, Context.MODE_PRIVATE)
                    prefs.edit()
                        .putString("user_name", userName)
                        .putString("voice_lang", voiceLang)
                        .putString("stop_btn_label", stopBtnLabel)
                        .putString("ringing_title", ringingTitle)
                        .apply()
                    val testIntent = Intent(this, WaterAlarmService::class.java).apply {
                        action = WaterAlarmService.ACTION_TEST_ONCE
                    }
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        startForegroundService(testIntent)
                    } else {
                        startService(testIntent)
                    }
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        volumeObserver?.let {
            try { contentResolver.unregisterContentObserver(it) } catch (_: Exception) {}
        }
        super.onDestroy()
    }
}
