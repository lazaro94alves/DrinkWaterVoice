package com.lazaro.drinkwatervoice

import android.app.Activity
import android.app.KeyguardManager
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.os.Build
import android.os.Bundle
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.TextView
import com.google.android.gms.ads.AdRequest
import com.google.android.gms.ads.AdSize
import com.google.android.gms.ads.AdView

class AlarmRingActivity : Activity() {

    companion object {
        private var currentInstance: AlarmRingActivity? = null

        fun closeIfOpen() {
            val inst = currentInstance ?: return
            inst.runOnUiThread {
                try {
                    inst.finish()
                } catch (_: Exception) {}
            }
        }
    }

    private var adView: AdView? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        currentInstance = this

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                    WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON or
                    WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
            )
        }

        val prefs = getSharedPreferences(WaterAlarmReceiver.PREFS_NAME, Context.MODE_PRIVATE)
        val userName = prefs.getString("user_name", "Friend") ?: "Friend"
        val voiceLang = prefs.getString("voice_lang", "en-US") ?: "en-US"
        val stopLabel = prefs.getString("stop_btn_label", "Turn Off Alarm") ?: "Turn Off Alarm"
        val phraseText = WaterSoundEngine.buildSpokenPhrase(voiceLang, userName)

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(Color.parseColor("#0B141A"))
            setPadding(48, 96, 48, 72)
            gravity = Gravity.CENTER_HORIZONTAL
        }

        val centerBox = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                0,
                1f
            )
        }

        val iconView = TextView(this).apply {
            text = "💧⏰"
            textSize = 54f
            gravity = Gravity.CENTER
        }

        val titleView = TextView(this).apply {
            text = phraseText
            setTextColor(Color.WHITE)
            textSize = 24f
            setTypeface(null, Typeface.BOLD)
            gravity = Gravity.CENTER
            setPadding(16, 36, 16, 48)
        }

        val stopBtn = Button(this).apply {
            text = stopLabel
            setTextColor(Color.WHITE)
            textSize = 18f
            setTypeface(null, Typeface.BOLD)
            setBackgroundColor(Color.parseColor("#D32F2F"))
            setPadding(48, 32, 48, 32)
            setOnClickListener {
                val stopIntent = Intent(this@AlarmRingActivity, WaterAlarmService::class.java).apply {
                    action = WaterAlarmService.ACTION_STOP_THIS_ALARM
                }
                startService(stopIntent)
                finish()
            }
        }

        centerBox.addView(iconView)
        centerBox.addView(titleView)
        centerBox.addView(stopBtn)
        root.addView(centerBox)

        val bannerContainer = FrameLayout(this).apply {
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            )
        }
        root.addView(bannerContainer)
        setContentView(root)

        if (isDeviceUnlocked() && hasInternetConnection()) {
            try {
                val banner = AdView(this).apply {
                    adUnitId = "ca-app-pub-1196327630205654/9046362603"
                    setAdSize(AdSize.BANNER)
                }
                bannerContainer.addView(banner)
                banner.loadAd(AdRequest.Builder().build())
                adView = banner
            } catch (_: Exception) {}
        }
    }

    private fun isDeviceUnlocked(): Boolean {
        val km = getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
        return !km.isKeyguardLocked
    }

    private fun hasInternetConnection(): Boolean {
        val cm = getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        val net = cm.activeNetwork ?: return false
        val caps = cm.getNetworkCapabilities(net) ?: return false
        return caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
    }

    override fun onDestroy() {
        try { adView?.destroy() } catch (_: Exception) {}
        if (currentInstance == this) currentInstance = null
        super.onDestroy()
    }
}
