package com.lazaro.drinkwatervoice

import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothProfile
import android.content.Context
import android.media.AudioAttributes
import android.media.AudioDeviceInfo
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioTrack
import android.os.Build
import kotlin.math.PI
import kotlin.math.exp
import kotlin.math.sin

object WaterSoundEngine {

    private var activeTrack: AudioTrack? = null

    fun isHeadsetOrBluetoothConnected(context: Context): Boolean {
        val am = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val devices = am.getDevices(AudioManager.GET_DEVICES_OUTPUTS)
            for (dev in devices) {
                when (dev.type) {
                    AudioDeviceInfo.TYPE_WIRED_HEADSET,
                    AudioDeviceInfo.TYPE_WIRED_HEADPHONES,
                    AudioDeviceInfo.TYPE_USB_HEADSET,
                    AudioDeviceInfo.TYPE_BLUETOOTH_A2DP,
                    AudioDeviceInfo.TYPE_BLUETOOTH_SCO -> return true
                }
            }
        }
        try {
            val bt = BluetoothAdapter.getDefaultAdapter()
            if (bt != null && bt.isEnabled) {
                val a2dp = bt.getProfileConnectionState(BluetoothProfile.A2DP)
                val headset = bt.getProfileConnectionState(BluetoothProfile.HEADSET)
                if (a2dp == BluetoothProfile.STATE_CONNECTED || headset == BluetoothProfile.STATE_CONNECTED) {
                    return true
                }
            }
        } catch (_: SecurityException) {
        }
        return false
    }

    fun isDoNotDisturbActive(context: Context): Boolean {
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as android.app.NotificationManager
        val filter = nm.currentInterruptionFilter
        return filter != android.app.NotificationManager.INTERRUPTION_FILTER_ALL &&
               filter != android.app.NotificationManager.INTERRUPTION_FILTER_UNKNOWN
    }

    fun applySmartMaxVolume(context: Context): Float {
        val am = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val max = am.getStreamMaxVolume(AudioManager.STREAM_MUSIC).coerceAtLeast(1)
        if (!isHeadsetOrBluetoothConnected(context) && !isDoNotDisturbActive(context)) {
            am.setStreamVolume(AudioManager.STREAM_MUSIC, max, 0)
            return 1.0f
        }
        val current = am.getStreamVolume(AudioManager.STREAM_MUSIC)
        return (current.toFloat() / max.toFloat()).coerceIn(0f, 1f)
    }

    fun stopMelody() {
        try {
            activeTrack?.pause()
            activeTrack?.flush()
            activeTrack?.release()
        } catch (_: Exception) {
        } finally {
            activeTrack = null
        }
    }
    fun playFourSecondMelody(onComplete: () -> Unit) {
        stopMelody()
        Thread {
            try {
                val sampleRate = 44100
                val totalSeconds = 3.85
                val totalSamples = (sampleRate * totalSeconds).toInt()
                val buffer = ShortArray(totalSamples)

                data class MarimbaNote(
                    val startSec: Double,
                    val durSec: Double,
                    val freq: Double,
                    val harmony: Double
                )

                val notes = listOf(
                    MarimbaNote(0.00, 0.32, 523.25, 659.25),  // C5
                    MarimbaNote(0.22, 0.32, 659.25, 783.99),  // E5
                    MarimbaNote(0.44, 0.32, 783.99, 1046.50), // G5
                    MarimbaNote(0.66, 0.42, 1046.50, 1318.51),// C6
                    MarimbaNote(1.05, 0.30, 880.00, 1046.50), // A5
                    MarimbaNote(1.28, 0.30, 1046.50, 1318.51),// C6
                    MarimbaNote(1.52, 0.45, 1174.66, 1567.98),// D6
                    MarimbaNote(1.98, 0.28, 1046.50, 1318.51),// C6
                    MarimbaNote(2.22, 0.28, 1318.51, 1567.98),// E6
                    MarimbaNote(2.48, 0.35, 1567.98, 2093.00),// G6
                    MarimbaNote(2.85, 0.95, 2093.00, 2637.02) // C7 alegre final
                )

                for (i in 0 until totalSamples) {
                    val t = i.toDouble() / sampleRate
                    var signal = 0.0
                    for (n in notes) {
                        val dt = t - n.startSec
                        if (dt >= 0.0 && dt <= n.durSec) {
                            val attack = (dt / 0.012).coerceAtMost(1.0)
                            val decay = exp(-6.2 * dt)
                            val env = attack * decay
                            val wave =
                                0.58 * sin(2.0 * PI * n.freq * dt) +
                                0.27 * sin(2.0 * PI * n.harmony * dt) +
                                0.15 * sin(2.0 * PI * (n.freq * 2.0) * dt)
                            signal += wave * env
                        }
                    }
                    val clamped = (signal * 0.48).coerceIn(-0.98, 0.98)
                    buffer[i] = (clamped * Short.MAX_VALUE).toInt().toShort()
                }

                val attrs = AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build()

                val format = AudioFormat.Builder()
                    .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                    .setSampleRate(sampleRate)
                    .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                    .build()

                val track = AudioTrack(
                    attrs,
                    format,
                    buffer.size * 2,
                    AudioTrack.MODE_STATIC,
                    AudioManager.AUDIO_SESSION_ID_GENERATE
                )
                activeTrack = track
                track.write(buffer, 0, buffer.size)
                track.play()

                Thread.sleep(3650L)
                onComplete()
                Thread.sleep(250L)
                stopMelody()
            } catch (_: Exception) {
                stopMelody()
                onComplete()
            }
        }.start()
    }
}
