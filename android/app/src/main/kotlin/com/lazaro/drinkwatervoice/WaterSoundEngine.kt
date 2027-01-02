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
                val totalSeconds = 4.0
                val totalSamples = (sampleRate * totalSeconds).toInt()
                val buffer = ShortArray(totalSamples)

                data class ChordNote(
                    val startSec: Double,
                    val durSec: Double,
                    val f1: Double,
                    val f2: Double,
                    val f3: Double
                )

                val notes = listOf(
                    ChordNote(0.00, 0.75, 523.25, 659.25, 783.99),   // C5 + E5 + G5
                    ChordNote(0.55, 0.75, 587.33, 739.99, 880.00),   // D5 + F#5 + A5
                    ChordNote(1.10, 0.85, 659.25, 830.61, 987.77),   // E5 + G#5 + B5
                    ChordNote(1.75, 0.85, 783.99, 987.77, 1174.66),  // G5 + B5 + D6
                    ChordNote(2.40, 1.55, 1046.50, 1318.51, 1567.98) // C6 + E6 + G6
                )

                for (i in 0 until totalSamples) {
                    val t = i.toDouble() / sampleRate
                    var signal = 0.0
                    for (n in notes) {
                        val dt = t - n.startSec
                        if (dt >= 0.0 && dt <= n.durSec) {
                            val attack = (dt / 0.02).coerceAtMost(1.0)
                            val decay = exp(-3.4 * dt)
                            val env = attack * decay
                            val wave =
                                0.50 * sin(2.0 * PI * n.f1 * dt) +
                                0.30 * sin(2.0 * PI * n.f2 * dt) +
                                0.20 * sin(2.0 * PI * n.f3 * dt) +
                                0.12 * sin(2.0 * PI * (n.f1 * 2.0) * dt)
                            signal += wave * env
                        }
                    }
                    val clamped = (signal * 0.42).coerceIn(-0.98, 0.98)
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

                Thread.sleep(4050L)
                stopMelody()
            } catch (_: Exception) {
                stopMelody()
            } finally {
                onComplete()
            }
        }.start()
    }
}
