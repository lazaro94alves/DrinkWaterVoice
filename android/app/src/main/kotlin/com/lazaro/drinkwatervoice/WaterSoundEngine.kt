package com.lazaro.drinkwatervoice

import android.app.NotificationManager
import android.content.Context
import android.media.AudioAttributes
import android.media.AudioDeviceInfo
import android.media.AudioFocusRequest
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioTrack
import android.os.Build
import kotlin.math.PI
import kotlin.math.exp
import kotlin.math.sin

object WaterSoundEngine {

    private var activeTrack: AudioTrack? = null

    fun canPlayAudioNow(context: Context): Boolean {
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (nm.currentInterruptionFilter != NotificationManager.INTERRUPTION_FILTER_ALL) {
            return false
        }
        val am = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val mode = am.mode
        if (mode == AudioManager.MODE_IN_CALL || mode == AudioManager.MODE_IN_COMMUNICATION || mode == AudioManager.MODE_RINGTONE) {
            return false
        }
        return true
    }

    fun isHeadsetConnected(context: Context): Boolean {
        val am = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val devices = am.getDevices(AudioManager.GET_DEVICES_OUTPUTS)
        for (d in devices) {
            val t = d.type
            if (t == AudioDeviceInfo.TYPE_WIRED_HEADSET ||
                t == AudioDeviceInfo.TYPE_WIRED_HEADPHONES ||
                t == AudioDeviceInfo.TYPE_BLUETOOTH_A2DP ||
                t == AudioDeviceInfo.TYPE_BLUETOOTH_SCO ||
                t == AudioDeviceInfo.TYPE_USB_HEADSET ||
                t == AudioDeviceInfo.TYPE_BLE_HEADSET) {
                return true
            }
        }
        return false
    }

    fun applySmartMaxVolume(context: Context): Float {
        val am = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val max = am.getStreamMaxVolume(AudioManager.STREAM_MUSIC).coerceAtLeast(1)
        if (!isHeadsetConnected(context) && canPlayAudioNow(context)) {
            try {
                am.setStreamVolume(AudioManager.STREAM_MUSIC, max, 0)
            } catch (_: Exception) {}
        }
        val cur = am.getStreamVolume(AudioManager.STREAM_MUSIC)
        return (cur.toFloat() / max.toFloat()).coerceIn(0f, 1f)
    }

    fun buildSpokenPhrase(voiceLang: String, rawName: String): String {
        val cleanName = rawName.replace(Regex("[^\\p{L}\\p{N} .'-]"), "").trim().take(25)
        val name = if (cleanName.isEmpty()) "Friend" else cleanName
        val code = voiceLang.lowercase()
        return when {
            code.startsWith("pt") -> "Oi, $name! Hora de beber água!"
            code.startsWith("es") -> "¡Hola, $name! ¡Hora de beber agua!"
            code.startsWith("fr") -> "Bonjour $name ! Il est temps de boire de l'eau !"
            code.startsWith("de") -> "Hallo $name! Zeit, Wasser zu trinken!"
            code.startsWith("it") -> "Ciao $name! È ora di bere acqua!"
            code.startsWith("ru") -> "Привет, $name! Пора выпить воды!"
            code.startsWith("ar") -> "مرحباً $name، حان وقت شرب الماء!"
            code.startsWith("hi") -> "नमस्ते $name, पानी पीने का समय हो गया है!"
            code.startsWith("ja") -> "${name}さん、お水を飲む時間ですよ！"
            code.startsWith("ko") -> "${name}님, 물 마실 시간이에요!"
            code.startsWith("zh") -> "你好 $name，该喝水了！"
            code.startsWith("tr") -> "Merhaba $name! Su içme zamanı!"
            code.startsWith("pl") -> "Cześć $name! Czas napić się wody!"
            code.startsWith("nl") -> "Hoi $name! Tijd om water te drinken!"
            code.startsWith("id") -> "Hai $name! Waktunya minum air!"
            code.startsWith("vi") -> "Chào $name! Đến giờ uống nước rồi!"
            code.startsWith("th") -> "สวัสดี $name ได้เวลาดื่มน้ำแล้ว!"
            code.startsWith("uk") -> "Привіт, $name! Час випити води!"
            code.startsWith("ro") -> "Bună $name! Este timpul să bei apă!"
            code.startsWith("sv") -> "Hej $name! Dags att dricka vatten!"
            code.startsWith("el") -> "Γεια σου $name! Ώρα να πιεις νερό!"
            code.startsWith("he") -> "שלום $name, הגיע הזמן לשתות מים!"
            code.startsWith("bn") -> "হ্যালো $name, পানি পান করার সময় হয়েছে!"
            code.startsWith("ur") -> "ہیلو $name، پانی پینے کا وقت ہو گیا ہے!"
            code.startsWith("fa") -> "سلام $name، وقت نوشیدن آب است!"
            code.startsWith("sw") -> "Habari $name! Ni wakati wa kunywa maji!"
            code.startsWith("ms") -> "Hai $name! Masa untuk minum air!"
            code.startsWith("cs") -> "Ahoj $name! Čas napít se vody!"
            code.startsWith("hu") -> "Szia $name! Ideje vizet inni!"
            code.startsWith("fi") -> "Hei $name! Aika juoda vettä!"
            code.startsWith("no") -> "Hei $name! På tide å drikke vann!"
            code.startsWith("da") -> "Hej $name! Tid til at drikke vand!"
            else -> "Hi, $name! Time to drink water!"
        }
    }

    fun playCrystalWave4Sec(context: Context, onComplete: () -> Unit) {
        stopMelody()
        if (!canPlayAudioNow(context)) {
            onComplete()
            return
        }
        applySmartMaxVolume(context)
        val am = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val attrs = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_MEDIA)
            .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
            .build()
        val focusReq = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK)
                .setAudioAttributes(attrs)
                .build().also { am.requestAudioFocus(it) }
        } else {
            @Suppress("DEPRECATION")
            am.requestAudioFocus(null, AudioManager.STREAM_MUSIC, AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK)
            null
        }

        Thread {
            try {
                val sampleRate = 44100
                val totalSamples = sampleRate * 4
                val buffer = ShortArray(totalSamples)
                val notes = listOf(
                    Triple(0.00, 0.55, 783.99),
                    Triple(0.55, 1.10, 659.25),
                    Triple(1.10, 1.48, 880.00),
                    Triple(1.48, 1.85, 1046.50),
                    Triple(1.85, 3.10, 1174.66),
                    Triple(3.10, 4.00, 1046.50)
                )
                for (i in 0 until totalSamples) {
                    val t = i.toDouble() / sampleRate.toDouble()
                    var sample = 0.0
                    for ((start, end, freq) in notes) {
                        if (t >= start && t < end) {
                            val localT = t - start
                            val dur = end - start
                            val attack = (localT / 0.025).coerceAtMost(1.0)
                            val release = if (t >= 3.10) ((4.00 - t) / 0.90).coerceIn(0.0, 1.0) else exp(-localT * 1.4)
                            val env = attack * release
                            val fund = sin(2.0 * PI * freq * localT)
                            val oct = 0.35 * sin(2.0 * PI * (freq * 2.0) * localT)
                            val fifth = 0.12 * exp(-localT * 18.0) * sin(2.0 * PI * (freq * 1.5) * localT)
                            sample += env * (fund + oct + fifth)
                        }
                    }
                    val scaled = (sample * 22000.0).coerceIn(-32767.0, 32767.0)
                    buffer[i] = scaled.toInt().toShort()
                }
                val track = AudioTrack.Builder()
                    .setAudioAttributes(attrs)
                    .setAudioFormat(
                        AudioFormat.Builder()
                            .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                            .setSampleRate(sampleRate)
                            .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                            .build()
                    )
                    .setBufferSizeInBytes(buffer.size * 2)
                    .setTransferMode(AudioTrack.MODE_STATIC)
                    .build()
                activeTrack = track
                track.write(buffer, 0, buffer.size)
                track.play()
                Thread.sleep(4050)
                try {
                    track.stop()
                    track.release()
                } catch (_: Exception) {}
                if (activeTrack == track) activeTrack = null
            } catch (_: Exception) {
            } finally {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && focusReq != null) {
                    try { am.abandonAudioFocusRequest(focusReq) } catch (_: Exception) {}
                }
                onComplete()
            }
        }.start()
    }

    fun stopMelody() {
        try {
            activeTrack?.stop()
            activeTrack?.release()
        } catch (_: Exception) {}
        activeTrack = null
    }
}
