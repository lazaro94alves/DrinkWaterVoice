package com.lazaro.drinkwatervoice

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import java.util.Calendar

class WaterAlarmReceiver : BroadcastReceiver() {

    companion object {
        const val ACTION_TRIGGER_ALARM = "com.lazaro.drinkwatervoice.ACTION_TRIGGER_ALARM"
        const val ACTION_SILENT_EXPIRED_5M = "com.lazaro.drinkwatervoice.ACTION_SILENT_EXPIRED_5M"
        const val ACTION_SILENT_EXPIRED_7AM = "com.lazaro.drinkwatervoice.ACTION_SILENT_EXPIRED_7AM"
        const val PREFS_NAME = "water_alarm_native_prefs"

        fun scheduleSequence(
            context: Context,
            timesList: List<String>,
            daysCount: Int,
            userName: String,
            voiceLang: String,
            appLang: String,
            stopBtnLabel: String,
            ringingTitle: String,
            expiredTitle: String,
            expiredBody: String
        ): Long {
            cancelAllScheduled(context)
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val now = System.currentTimeMillis()
            val sortedTimes = timesList.distinct().sorted()
            val triggerTimestamps = mutableListOf<Long>()

            for (dayOffset in 0 until daysCount) {
                for (hhmm in sortedTimes) {
                    val parts = hhmm.split(":")
                    if (parts.size != 2) continue
                    val h = parts[0].toIntOrNull() ?: continue
                    val m = parts[1].toIntOrNull() ?: continue
                    val target = Calendar.getInstance().apply {
                        timeInMillis = now
                        add(Calendar.DAY_OF_YEAR, dayOffset)
                        set(Calendar.HOUR_OF_DAY, h)
                        set(Calendar.MINUTE, m)
                        set(Calendar.SECOND, 0)
                        set(Calendar.MILLISECOND, 0)
                    }
                    var ts = target.timeInMillis
                    if (daysCount == 1 && ts <= now + 5000L) {
                        ts += 24L * 3600L * 1000L
                    } else if (daysCount > 1 && dayOffset == 0 && ts <= now + 5000L) {
                        ts += daysCount.toLong() * 24L * 3600L * 1000L
                    }
                    triggerTimestamps.add(ts)
                }
            }

            triggerTimestamps.sort()
            if (triggerTimestamps.isEmpty()) return 0L

            val lastAlarmTs = triggerTimestamps.last()
            val silent5mTs = lastAlarmTs + (5L * 60L * 1000L)
            val nextMorning7Am = Calendar.getInstance().apply {
                timeInMillis = lastAlarmTs
                add(Calendar.DAY_OF_YEAR, 1)
                set(Calendar.HOUR_OF_DAY, 7)
                set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }.timeInMillis

            prefs.edit()
                .putString("times_csv", sortedTimes.joinToString(","))
                .putInt("days_count", daysCount)
                .putString("user_name", userName)
                .putString("voice_lang", voiceLang)
                .putString("app_lang", appLang)
                .putString("stop_btn_label", stopBtnLabel)
                .putString("ringing_title", ringingTitle)
                .putString("expired_title", expiredTitle)
                .putString("expired_body", expiredBody)
                .putString("timestamps_csv", triggerTimestamps.joinToString(","))
                .putLong("last_alarm_ts", lastAlarmTs)
                .putLong("silent_5m_ts", silent5mTs)
                .putLong("silent_7am_ts", nextMorning7Am)
                .putBoolean("cycle_active", true)
                .apply()

            armExactTimestamps(context, triggerTimestamps, silent5mTs, nextMorning7Am)
            return lastAlarmTs
        }

        fun armExactTimestamps(
            context: Context,
            timestamps: List<Long>,
            silent5mTs: Long,
            silent7AmTs: Long
        ) {
            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val now = System.currentTimeMillis()
            timestamps.forEachIndexed { idx, ts ->
                if (ts > now) {
                    val intent = Intent(context, WaterAlarmReceiver::class.java).apply {
                        this.action = ACTION_TRIGGER_ALARM
                        putExtra("alarm_ts", ts)
                        putExtra("is_last", ts == timestamps.last())
                    }
                    val pi = PendingIntent.getBroadcast(
                        context,
                        2000 + idx,
                        intent,
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                    )
                    scheduleExactCompat(am, ts, pi)
                }
            }
            if (silent5mTs > now) {
                val exp5Intent = Intent(context, WaterAlarmReceiver::class.java).apply {
                    this.action = ACTION_SILENT_EXPIRED_5M
                }
                val exp5Pi = PendingIntent.getBroadcast(
                    context,
                    9998,
                    exp5Intent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                scheduleExactCompat(am, silent5mTs, exp5Pi)
            }

            if (silent7AmTs > now) {
                val exp7Intent = Intent(context, WaterAlarmReceiver::class.java).apply {
                    this.action = ACTION_SILENT_EXPIRED_7AM
                }
                val exp7Pi = PendingIntent.getBroadcast(
                    context,
                    9999,
                    exp7Intent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                scheduleExactCompat(am, silent7AmTs, exp7Pi)
            }
        }

        private fun scheduleExactCompat(am: AlarmManager, triggerAtMillis: Long, pi: PendingIntent) {
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !am.canScheduleExactAlarms()) {
                    am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMillis, pi)
                } else {
                    am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMillis, pi)
                }
            } catch (_: Exception) {
                am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMillis, pi)
            }
        }

        fun cancelAllScheduled(context: Context) {
            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            for (idx in 0..300) {
                val intent = Intent(context, WaterAlarmReceiver::class.java).apply {
                    this.action = ACTION_TRIGGER_ALARM
                }
                val pi = PendingIntent.getBroadcast(
                    context,
                    2000 + idx,
                    intent,
                    PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE
                )
                if (pi != null) {
                    am.cancel(pi)
                    pi.cancel()
                }
            }
            listOf(9998 to ACTION_SILENT_EXPIRED_5M, 9999 to ACTION_SILENT_EXPIRED_7AM).forEach { (reqCode, act) ->
                val expIntent = Intent(context, WaterAlarmReceiver::class.java).apply {
                    this.action = act
                }
                val expPi = PendingIntent.getBroadcast(
                    context,
                    reqCode,
                    expIntent,
                    PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE
                )
                if (expPi != null) {
                    am.cancel(expPi)
                    expPi.cancel()
                }
            }
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            prefs.edit()
                .putBoolean("cycle_active", false)
                .putLong("last_alarm_ts", 0L)
                .apply()
        }

        fun showSilentRenewalNotification(context: Context, title: String, body: String) {
            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            val chId = "water_silent_renewal"
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val ch = NotificationChannel(chId, "Hydration Renewal", NotificationManager.IMPORTANCE_LOW).apply {
                    setSound(null, null)
                    enableVibration(false)
                }
                nm.createNotificationChannel(ch)
            }
            val openIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra("open_ads_direct", true)
            }
            val pi = PendingIntent.getActivity(
                context,
                7777,
                openIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            val notif = android.app.Notification.Builder(context, chId)
                .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
                .setContentTitle(title)
                .setContentText(body)
                .setAutoCancel(true)
                .setContentIntent(pi)
                .build()
            nm.notify(7777, notif)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        val receivedAction = intent.action ?: return
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

        when (receivedAction) {
            ACTION_TRIGGER_ALARM -> {
                val isLast = intent.getBooleanExtra("is_last", false)
                if (isLast) {
                    prefs.edit().putBoolean("cycle_active", false).apply()
                }
                val svcIntent = Intent(context, WaterAlarmService::class.java).apply {
                    this.action = WaterAlarmService.ACTION_START_ONE_MINUTE
                }
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    context.startForegroundService(svcIntent)
                } else {
                    context.startService(svcIntent)
                }
            }

            ACTION_SILENT_EXPIRED_5M -> {
                prefs.edit().putBoolean("cycle_active", false).putLong("last_alarm_ts", 0L).apply()
                val title = prefs.getString("expired_title", "Drink Water Voice Alarm") ?: "Drink Water Voice Alarm"
                val body = prefs.getString("expired_body", "Your hydration alarm cycle has finished. Tap to reactivate.") ?: ""
                showSilentRenewalNotification(context, title, body)
            }

            ACTION_SILENT_EXPIRED_7AM -> {
                if (!prefs.getBoolean("cycle_active", false)) {
                    val title = prefs.getString("expired_title", "Drink Water Voice Alarm") ?: "Drink Water Voice Alarm"
                    val body = prefs.getString("expired_body", "Your hydration alarm cycle has finished. Tap to reactivate.") ?: ""
                    showSilentRenewalNotification(context, title, body)
                }
            }

            Intent.ACTION_BOOT_COMPLETED,
            "android.intent.action.QUICKBOOT_POWERON",
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED -> {
                val csv = prefs.getString("timestamps_csv", "") ?: ""
                val list = csv.split(",").mapNotNull { it.toLongOrNull() }
                val s5 = prefs.getLong("silent_5m_ts", 0L)
                val s7 = prefs.getLong("silent_7am_ts", 0L)
                if (prefs.getBoolean("cycle_active", false) && list.isNotEmpty()) {
                    armExactTimestamps(context, list, s5, s7)
                }
            }
        }
    }
}
