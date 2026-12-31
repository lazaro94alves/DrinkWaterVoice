package com.lazaro.drinkwatervoice

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import java.util.Locale

class WaterAlarmService : Service(), TextToSpeech.OnInitListener {

    companion object {
        const val ACTION_START_ONE_MINUTE = "com.lazaro.drinkwatervoice.ACTION_START_ONE_MINUTE"
        const val ACTION_STOP_THIS_ALARM = "com.lazaro.drinkwatervoice.ACTION_STOP_THIS_ALARM"
        const val ACTION_TEST_ONCE = "com.lazaro.drinkwatervoice.ACTION_TEST_ONCE"
        const val NOTIF_ID = 4401
        const val CHANNEL_ID = "water_alarm_ringing_ch"
        var isRingingNow = false
    }

    private var tts: TextToSpeech? = null
    private var ttsReady = false
    private val handler = Handler(Looper.getMainLooper())
    private var wakeLock: PowerManager.WakeLock? = null
    private var stepCount = 0
    private var isTestMode = false

    override fun onCreate() {
        super.onCreate()
        tts = TextToSpeech(this, this)
    }

    override fun onInit(status: Int) {
        if (status == TextToSpeech.SUCCESS) {
            ttsReady = true
            tts?.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
                override fun onStart(utteranceId: String?) {}
                override fun onDone(utteranceId: String?) {
                    AlarmRingActivity.closeIfOpen()
                    if (isTestMode) {
                        stopCurrentCycle()
                    }
                }
                @Deprecated("Deprecated in Java")
                override fun onError(utteranceId: String?) {
                    AlarmRingActivity.closeIfOpen()
                    if (isTestMode) {
                        stopCurrentCycle()
                    }
                }
            })
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_STOP_THIS_ALARM -> {
                stopCurrentCycle()
                return START_NOT_STICKY
            }
            ACTION_TEST_ONCE -> {
                isTestMode = true
                startForegroundWithNotif()
                acquireWake()
                handler.postDelayed({ triggerSingleRing(openScreen = false) }, 350)
                handler.postDelayed({ if (isTestMode) stopCurrentCycle() }, 10000)
                return START_NOT_STICKY
            }
            ACTION_START_ONE_MINUTE -> {
                isTestMode = false
                isRingingNow = true
                stepCount = 0
                handler.removeCallbacksAndMessages(null)
                startForegroundWithNotif()
                acquireWake()
                scheduleFourRingsInOneMinute()
                return START_NOT_STICKY
            }
        }
        return START_NOT_STICKY
    }

    private fun scheduleFourRingsInOneMinute() {
        val offsets = listOf(300L, 15000L, 30000L, 45000L)
        for (delayMs in offsets) {
            handler.postDelayed({
                if (isRingingNow) {
                    stepCount++
                    triggerSingleRing(openScreen = true)
                }
            }, delayMs)
        }
        handler.postDelayed({
            if (isRingingNow) {
                stopCurrentCycle()
            }
        }, 60000L)
    }
    private fun triggerSingleRing(openScreen: Boolean) {
        if (!WaterSoundEngine.canPlayAudioNow(this)) return
        val prefs = getSharedPreferences(WaterAlarmReceiver.PREFS_NAME, Context.MODE_PRIVATE)
        val userName = prefs.getString("user_name", "Friend") ?: "Friend"
        val voiceLang = prefs.getString("voice_lang", "en-US") ?: "en-US"
        val phrase = WaterSoundEngine.buildSpokenPhrase(voiceLang, userName)

        if (openScreen) {
            try {
                val ringIntent = Intent(this, AlarmRingActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                }
                startActivity(ringIntent)
            } catch (_: Exception) {}
        }

        WaterSoundEngine.playCrystalWave4Sec(this) {
            if (!isRingingNow && !isTestMode) {
                AlarmRingActivity.closeIfOpen()
                return@playCrystalWave4Sec
            }
            speakPhrase(voiceLang, phrase)
        }
    }

    private fun speakPhrase(voiceLang: String, phrase: String) {
        val engine = tts
        if (!ttsReady || engine == null) {
            handler.postDelayed({ AlarmRingActivity.closeIfOpen() }, 3000)
            return
        }
        try {
            val parts = voiceLang.split("-", "_")
            val locale = if (parts.size >= 2) Locale(parts[0], parts[1]) else Locale(parts[0])
            val res = engine.setLanguage(locale)
            if (res == TextToSpeech.LANG_MISSING_DATA || res == TextToSpeech.LANG_NOT_SUPPORTED) {
                engine.setLanguage(Locale.getDefault())
            }
            engine.setSpeechRate(0.96f)
            engine.speak(phrase, TextToSpeech.QUEUE_FLUSH, null, "water_utterance")
            handler.postDelayed({ AlarmRingActivity.closeIfOpen() }, 6500)
        } catch (_: Exception) {
            AlarmRingActivity.closeIfOpen()
        }
    }

    private fun startForegroundWithNotif() {
        val prefs = getSharedPreferences(WaterAlarmReceiver.PREFS_NAME, Context.MODE_PRIVATE)
        val title = prefs.getString("ringing_title", "Drink Water Voice Alarm") ?: "Drink Water Voice Alarm"
        val userName = prefs.getString("user_name", "") ?: ""
        val stopLabel = prefs.getString("stop_btn_label", "Turn Off Alarm") ?: "Turn Off Alarm"

        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val ch = NotificationChannel(CHANNEL_ID, "Water Alarm Active", NotificationManager.IMPORTANCE_HIGH).apply {
                setSound(null, null)
                enableVibration(false)
            }
            nm.createNotificationChannel(ch)
        }

        val stopIntent = Intent(this, WaterAlarmService::class.java).apply {
            action = ACTION_STOP_THIS_ALARM
        }
        val stopPi = PendingIntent.getService(
            this,
            5501,
            stopIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val fullIntent = Intent(this, AlarmRingActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val fullPi = PendingIntent.getActivity(
            this,
            5502,
            fullIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val notif = Notification.Builder(this, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
            .setContentTitle(title)
            .setContentText(userName)
            .setOngoing(true)
            .setFullScreenIntent(fullPi, true)
            .addAction(Notification.Action.Builder(null, stopLabel, stopPi).build())
            .build()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(NOTIF_ID, notif, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK)
        } else {
            startForeground(NOTIF_ID, notif)
        }
    }

    private fun acquireWake() {
        try {
            if (wakeLock == null) {
                val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
                wakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "DrinkWaterVoice::AlarmWake")
            }
            if (wakeLock?.isHeld != true) {
                wakeLock?.acquire(70000L)
            }
        } catch (_: Exception) {}
    }

    private fun stopCurrentCycle() {
        isRingingNow = false
        isTestMode = false
        handler.removeCallbacksAndMessages(null)
        WaterSoundEngine.stopMelody()
        try { tts?.stop() } catch (_: Exception) {}
        AlarmRingActivity.closeIfOpen()
        try {
            if (wakeLock?.isHeld == true) wakeLock?.release()
        } catch (_: Exception) {}
        try {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } catch (_: Exception) {}
        stopSelf()
    }

    override fun onDestroy() {
        stopCurrentCycle()
        try { tts?.shutdown() } catch (_: Exception) {}
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
