package com.lazaro.drinkwatervoice

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import java.io.File
import java.util.Locale

class WaterAlarmService : Service(), TextToSpeech.OnInitListener {

    companion object {
        const val ACTION_START_ONE_MINUTE = "com.lazaro.drinkwatervoice.ACTION_START_ONE_MINUTE"
        const val ACTION_STOP_THIS_ALARM = "com.lazaro.drinkwatervoice.ACTION_STOP_THIS_ALARM"
        const val ACTION_TEST_ONCE = "com.lazaro.drinkwatervoice.ACTION_TEST_ONCE"
        const val ACTION_CLOSE_RING_UI = "com.lazaro.drinkwatervoice.ACTION_CLOSE_RING_UI"
        const val CHANNEL_ID = "water_voice_alarm_ringing_v2"
        const val NOTIF_ID = 4401

        fun buildSpokenPhrase(langTag: String, name: String): String {
            val cleanName = name.trim().ifEmpty { "Friend" }
            val lang = langTag.lowercase(Locale.ROOT)
            return when {
                lang.startsWith("pt") -> "Oi, $cleanName! Hora de beber água!"
                lang.startsWith("es") -> "¡Hola, $cleanName! ¡Es hora de beber agua!"
                lang.startsWith("fr") -> "Bonjour, $cleanName ! Il est temps de boire de l'eau !"
                lang.startsWith("de") -> "Hallo, $cleanName! Es ist Zeit, Wasser zu trinken!"
                lang.startsWith("it") -> "Ciao, $cleanName! È ora di bere acqua!"
                lang.startsWith("ru") -> "Привет, $cleanName! Пора выпить воды!"
                lang.startsWith("ar") -> "مرحباً $cleanName! حان وقت شرب الماء!"
                lang.startsWith("hi") -> "नमस्ते $cleanName! पानी पीने का समय हो गया है!"
                lang.startsWith("ja") -> "${cleanName}さん、お水を飲む時間ですよ！"
                lang.startsWith("ko") -> "${cleanName}님, 물 마실 시간이에요!"
                lang.startsWith("zh") -> "你好，$cleanName！该喝水了！"
                lang.startsWith("tr") -> "Merhaba $cleanName! Su içme zamanı!"
                lang.startsWith("pl") -> "Cześć, $cleanName! Czas napić się wody!"
                lang.startsWith("nl") -> "Hallo, $cleanName! Het is tijd om water te drinken!"
                lang.startsWith("id") -> "Halo, $cleanName! Waktunya minum air!"
                lang.startsWith("vi") -> "Xin chào $cleanName! Đến giờ uống nước rồi!"
                lang.startsWith("th") -> "สวัสดี $cleanName! ได้เวลาดื่มน้ำแล้ว!"
                lang.startsWith("uk") -> "Привіт, $cleanName! Час випити води!"
                else -> "Hi, $cleanName! Time to drink water!"
            }
        }
    }

    private var tts: TextToSpeech? = null
    private var ttsReady = false
    private var voiceLocked = false
    private val mainHandler = Handler(Looper.getMainLooper())
    private var wakeLock: PowerManager.WakeLock? = null
    private var isStopped = false
    private var isSingleTest = false

    private var userName = "Friend"
    private var voiceLang = "en-US"
    private var stopBtnLabel = "Turn Off Alarm"
    private var ringingTitle = "Time to Drink Water!"

    private val cycleRunnable = object : Runnable {
        override fun run() {
            if (isStopped) return
            executeOneRingCycle()
            if (!isSingleTest) {
                mainHandler.postDelayed(this, 14_500L)
            }
        }
    }

    private val autoStopRunnable = Runnable {
        stopCurrentAlarmOnly()
    }

    override fun onCreate() {
        super.onCreate()
        val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
        wakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "DrinkWaterVoice::AlarmWakeLock").apply {
            acquire(75_000L)
        }
        val prefs = getSharedPreferences(WaterAlarmReceiver.PREFS_NAME, Context.MODE_PRIVATE)
        userName = prefs.getString("user_name", "Friend") ?: "Friend"
        voiceLang = prefs.getString("voice_lang", "en-US") ?: "en-US"
        tts = TextToSpeech(this, this, "com.google.android.tts")
    }

    override fun onInit(status: Int) {
        if (status == TextToSpeech.SUCCESS) {
            ttsReady = true
            lockFemaleNeuralVoiceOnce()
            prewarmTtsEngine()
        }
    }

    private fun lockFemaleNeuralVoiceOnce() {
        if (voiceLocked) return
        val engine = tts ?: return
        val targetLocale = Locale.forLanguageTag(voiceLang)
        engine.language = targetLocale
        try {
            val exactTag = targetLocale.toLanguageTag().lowercase(Locale.ROOT)
            val langPrefix = targetLocale.language.lowercase(Locale.ROOT)
            val allVoices = engine.voices?.toList().orEmpty()
            val exactCountryVoices = allVoices.filter { v ->
                v.locale.toLanguageTag().lowercase(Locale.ROOT) == exactTag && !v.isNetworkConnectionRequired
            }
            val pool = exactCountryVoices.ifEmpty {
                allVoices.filter { v ->
                    v.locale.language.lowercase(Locale.ROOT) == langPrefix &&
                    !v.locale.country.equals("PT", ignoreCase = true) &&
                    !v.isNetworkConnectionRequired
                }
            }
            val chosen = pool.firstOrNull { v ->
                val n = v.name.lowercase(Locale.ROOT)
                (n.contains("afs") || n.contains("female") || n.contains("sfg") || n.contains("wavenet") || n.contains("neural")) &&
                !n.contains("male") && !n.contains("ptd")
            } ?: pool.firstOrNull()
            if (chosen != null) {
                engine.voice = chosen
            }
            voiceLocked = true
        } catch (_: Exception) {
        }
        engine.setPitch(1.05f)
        engine.setSpeechRate(1.02f)
    }

    private fun prewarmTtsEngine() {
        val engine = tts ?: return
        try {
            val warmFile = File(cacheDir, "tts_warm.wav")
            engine.synthesizeToFile(" ", Bundle(), warmFile, "tts_warm_id")
        } catch (_: Exception) {
        }
    }
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val act = intent?.action ?: ACTION_START_ONE_MINUTE
        if (act == ACTION_STOP_THIS_ALARM) {
            stopCurrentAlarmOnly()
            return START_NOT_STICKY
        }

        val prefs = getSharedPreferences(WaterAlarmReceiver.PREFS_NAME, Context.MODE_PRIVATE)
        userName = prefs.getString("user_name", "Friend") ?: "Friend"
        voiceLang = prefs.getString("voice_lang", "en-US") ?: "en-US"
        stopBtnLabel = prefs.getString("stop_btn_label", "Turn Off Alarm") ?: "Turn Off Alarm"
        ringingTitle = prefs.getString("ringing_title", "Time to Drink Water!") ?: "Time to Drink Water!"

        if (ttsReady && !voiceLocked) {
            lockFemaleNeuralVoiceOnce()
            prewarmTtsEngine()
        }

        isSingleTest = (act == ACTION_TEST_ONCE)
        isStopped = false

        WaterSoundEngine.applySmartMaxVolume(this)
        startForeground(NOTIF_ID, buildRingingNotification())

        if (!isSingleTest) {
            val fullIntent = Intent(this, AlarmRingActivity::class.java).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
                putExtra("user_name", userName)
                putExtra("ringing_title", ringingTitle)
                putExtra("stop_btn_label", stopBtnLabel)
            }
            try { startActivity(fullIntent) } catch (_: Exception) {}
        }

        mainHandler.removeCallbacks(cycleRunnable)
        mainHandler.removeCallbacks(autoStopRunnable)
        mainHandler.post(cycleRunnable)
        mainHandler.postDelayed(autoStopRunnable, if (isSingleTest) 11_000L else 60_500L)
        return START_NOT_STICKY
    }

    private fun executeOneRingCycle() {
        if (isStopped) return
        WaterSoundEngine.applySmartMaxVolume(this)
        WaterSoundEngine.playFourSecondMelody {
            if (!isStopped) {
                mainHandler.post { speakDrinkWaterPhrase() }
            }
        }
    }

    private fun speakDrinkWaterPhrase() {
        if (isStopped || !ttsReady) return
        val engine = tts ?: return

        val attrs = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_MEDIA)
            .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
            .build()
        engine.setAudioAttributes(attrs)

        val phrase = buildSpokenPhrase(voiceLang, userName)
        val params = Bundle().apply {
            putInt(TextToSpeech.Engine.KEY_PARAM_STREAM, android.media.AudioManager.STREAM_MUSIC)
        }
        engine.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
            override fun onStart(utteranceId: String?) {}
            override fun onDone(utteranceId: String?) {
                if (isSingleTest) mainHandler.post { stopCurrentAlarmOnly() }
            }
            @Deprecated("Deprecated in Java")
            override fun onError(utteranceId: String?) {
                if (isSingleTest) mainHandler.post { stopCurrentAlarmOnly() }
            }
        })
        engine.speak(phrase, TextToSpeech.QUEUE_FLUSH, params, "water_voice_utterance")
    }

    private fun buildRingingNotification(): Notification {
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val ch = NotificationChannel(CHANNEL_ID, "Water Voice Alarm", NotificationManager.IMPORTANCE_HIGH).apply {
                setSound(null, null)
                enableVibration(true)
            }
            nm.createNotificationChannel(ch)
        }
        val stopIntent = Intent(this, WaterAlarmService::class.java).apply {
            this.action = ACTION_STOP_THIS_ALARM
        }
        val stopPi = PendingIntent.getService(
            this, 4402, stopIntent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val fullIntent = Intent(this, AlarmRingActivity::class.java).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
            putExtra("user_name", userName)
            putExtra("ringing_title", ringingTitle)
            putExtra("stop_btn_label", stopBtnLabel)
        }
        val fullPi = PendingIntent.getActivity(
            this, 4403, fullIntent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        return builder
            .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
            .setContentTitle(ringingTitle)
            .setContentText(buildSpokenPhrase(voiceLang, userName))
            .setCategory(Notification.CATEGORY_ALARM)
            .setOngoing(true)
            .setFullScreenIntent(fullPi, true)
            .addAction(Notification.Action.Builder(null, stopBtnLabel, stopPi).build())
            .build()
    }

    private fun stopCurrentAlarmOnly() {
        if (isStopped) return
        isStopped = true
        mainHandler.removeCallbacks(cycleRunnable)
        mainHandler.removeCallbacks(autoStopRunnable)
        WaterSoundEngine.stopMelody()
        try { tts?.stop() } catch (_: Exception) {}
        sendBroadcast(Intent(ACTION_CLOSE_RING_UI))
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    override fun onDestroy() {
        isStopped = true
        mainHandler.removeCallbacksAndMessages(null)
        WaterSoundEngine.stopMelody()
        try {
            tts?.stop()
            tts?.shutdown()
        } catch (_: Exception) {}
        try {
            if (wakeLock?.isHeld == true) wakeLock?.release()
        } catch (_: Exception) {}
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
