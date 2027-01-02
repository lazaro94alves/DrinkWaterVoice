package com.lazaro.drinkwatervoice

import android.app.Activity
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Bundle
import android.view.Gravity
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView

class AlarmRingActivity : Activity() {

    private val closeReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            finish()
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        }
        window.addFlags(
            WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON or
            WindowManager.LayoutParams.FLAG_ALLOW_LOCK_WHILE_SCREEN_ON
        )

        val prefs = getSharedPreferences(WaterAlarmReceiver.PREFS_NAME, Context.MODE_PRIVATE)
        val userName = intent.getStringExtra("user_name") ?: prefs.getString("user_name", "Friend") ?: "Friend"
        val voiceLang = prefs.getString("voice_lang", "en-US") ?: "en-US"
        val titleText = intent.getStringExtra("ringing_title") ?: prefs.getString("ringing_title", "Time to Drink Water!") ?: "Time to Drink Water!"
        val stopLabel = intent.getStringExtra("stop_btn_label") ?: prefs.getString("stop_btn_label", "Turn Off Alarm") ?: "Turn Off Alarm"

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.parseColor("#E6F7F0"))
            setPadding(56, 56, 56, 56)
        }

        val titleView = TextView(this).apply {
            text = titleText
            textSize = 26f
            setTypeface(null, Typeface.BOLD)
            setTextColor(Color.parseColor("#0D3B2E"))
            gravity = Gravity.CENTER
        }

        val msgView = TextView(this).apply {
            text = WaterAlarmService.buildSpokenPhrase(voiceLang, userName)
            textSize = 20f
            setTextColor(Color.parseColor("#1B8A5A"))
            gravity = Gravity.CENTER
            setPadding(0, 32, 0, 64)
        }

        val btnBg = GradientDrawable().apply {
            setColor(Color.parseColor("#D32F2F"))
            cornerRadius = 36f
        }

        val stopBtn = Button(this).apply {
            text = stopLabel
            textSize = 18f
            setTypeface(null, Typeface.BOLD)
            setTextColor(Color.WHITE)
            background = btnBg
            setPadding(64, 36, 64, 36)
            setOnClickListener {
                val stopIntent = Intent(this@AlarmRingActivity, WaterAlarmService::class.java).apply {
                    this.action = WaterAlarmService.ACTION_STOP_THIS_ALARM
                }
                startService(stopIntent)
                finish()
            }
        }

        root.addView(titleView)
        root.addView(msgView)
        root.addView(stopBtn)
        setContentView(root)

        val filter = IntentFilter(WaterAlarmService.ACTION_CLOSE_RING_UI)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(closeReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            registerReceiver(closeReceiver, filter)
        }
    }

    override fun onDestroy() {
        try { unregisterReceiver(closeReceiver) } catch (_: Exception) {}
        super.onDestroy()
    }
}
