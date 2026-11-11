package com.andy.fielddogwater.notifications

import android.Manifest
import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.pm.PackageManager
import android.os.Build
import androidx.annotation.StringRes
import androidx.core.content.ContextCompat
import com.andy.fielddogwater.R
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale
import java.util.UUID

data class ReminderSlot(
    val id: String = UUID.randomUUID().toString(),
    val hour: Int,
    val minute: Int,
    val isEnabled: Boolean = true
) {
    val timeFormatted: String
        get() = String.format(Locale.getDefault(), "%02d:%02d", hour, minute)
}

enum class ReminderInterval(
    val minutes: Int,
    @StringRes val titleRes: Int
) {
    THIRTY_MINUTES(30, R.string.reminder_interval_30m),
    ONE_HOUR(60, R.string.reminder_interval_1h),
    TWO_HOURS(120, R.string.reminder_interval_2h),
    THREE_HOURS(180, R.string.reminder_interval_3h),
    FOUR_HOURS(240, R.string.reminder_interval_4h);

    companion object {
        fun fromMinutes(minutes: Int): ReminderInterval {
            return entries.find { it.minutes == minutes } ?: TWO_HOURS
        }
    }
}

object HydrationReminderManager {
    const val CHANNEL_ID = "fielddog_hydration_reminders"
    private const val PREFS_NAME = "fielddog_reminders"

    private const val KEY_ENABLED = "fielddog_notif_enabled"
    private const val KEY_START_HOUR = "fielddog_notif_start_hour"
    private const val KEY_START_MINUTE = "fielddog_notif_start_minute"
    private const val KEY_END_HOUR = "fielddog_notif_end_hour"
    private const val KEY_END_MINUTE = "fielddog_notif_end_minute"
    private const val KEY_INTERVAL = "fielddog_notif_interval"
    private const val KEY_QUIET_ENABLED = "fielddog_notif_quiet_enabled"
    private const val KEY_QUIET_START_HOUR = "fielddog_notif_quiet_start_hour"
    private const val KEY_QUIET_START_MINUTE = "fielddog_notif_quiet_start_minute"
    private const val KEY_QUIET_END_HOUR = "fielddog_notif_quiet_end_hour"
    private const val KEY_QUIET_END_MINUTE = "fielddog_notif_quiet_end_minute"
    private const val KEY_RECOMMENDED_ML = "fielddog_notif_recommended_ml"

    const val EXTRA_DOG_NAME = "extra_dog_name"
    const val EXTRA_RECOMMENDED_ML = "extra_recommended_ml"
    const val EXTRA_SLOT_HOUR = "extra_slot_hour"
    const val EXTRA_SLOT_MINUTE = "extra_slot_minute"

    private const val ALARM_REQUEST_CODE_BASE = 1000

    private fun getPrefs(context: Context): SharedPreferences {
        return context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    }

    fun hasNotificationPermission(context: Context): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.POST_NOTIFICATIONS
            ) == PackageManager.PERMISSION_GRANTED
        } else {
            true
        }
    }

    fun createNotificationChannel(context: Context) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val name = context.getString(R.string.notification_channel_name)
            val descriptionText = context.getString(R.string.notification_channel_desc)
            val importance = NotificationManager.IMPORTANCE_DEFAULT
            val channel = NotificationChannel(CHANNEL_ID, name, importance).apply {
                description = descriptionText
                enableVibration(true)
            }
            val notificationManager: NotificationManager =
                context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            notificationManager.createNotificationChannel(channel)
        }
    }

    // --- Settings Getters & Setters ---

    fun isNotificationsEnabled(context: Context): Boolean {
        return getPrefs(context).getBoolean(KEY_ENABLED, true)
    }

    fun setNotificationsEnabled(context: Context, enabled: Boolean) {
        getPrefs(context).edit().putBoolean(KEY_ENABLED, enabled).apply()
        if (enabled) {
            scheduleAllReminders(context)
        } else {
            cancelAllReminders(context)
        }
    }

    fun getStartTime(context: Context): Pair<Int, Int> {
        val prefs = getPrefs(context)
        return Pair(prefs.getInt(KEY_START_HOUR, 8), prefs.getInt(KEY_START_MINUTE, 0))
    }

    fun setStartTime(context: Context, hour: Int, minute: Int) {
        getPrefs(context).edit()
            .putInt(KEY_START_HOUR, hour)
            .putInt(KEY_START_MINUTE, minute)
            .apply()
        scheduleAllReminders(context)
    }

    fun getEndTime(context: Context): Pair<Int, Int> {
        val prefs = getPrefs(context)
        return Pair(prefs.getInt(KEY_END_HOUR, 22), prefs.getInt(KEY_END_MINUTE, 0))
    }

    fun setEndTime(context: Context, hour: Int, minute: Int) {
        getPrefs(context).edit()
            .putInt(KEY_END_HOUR, hour)
            .putInt(KEY_END_MINUTE, minute)
            .apply()
        scheduleAllReminders(context)
    }

    fun getIntervalMinutes(context: Context): Int {
        return getPrefs(context).getInt(KEY_INTERVAL, 120)
    }

    fun setIntervalMinutes(context: Context, minutes: Int) {
        getPrefs(context).edit().putInt(KEY_INTERVAL, minutes).apply()
        scheduleAllReminders(context)
    }

    fun isQuietHoursEnabled(context: Context): Boolean {
        return getPrefs(context).getBoolean(KEY_QUIET_ENABLED, true)
    }

    fun setQuietHoursEnabled(context: Context, enabled: Boolean) {
        getPrefs(context).edit().putBoolean(KEY_QUIET_ENABLED, enabled).apply()
        scheduleAllReminders(context)
    }

    fun getQuietStartTime(context: Context): Pair<Int, Int> {
        val prefs = getPrefs(context)
        return Pair(prefs.getInt(KEY_QUIET_START_HOUR, 22), prefs.getInt(KEY_QUIET_START_MINUTE, 0))
    }

    fun setQuietStartTime(context: Context, hour: Int, minute: Int) {
        getPrefs(context).edit()
            .putInt(KEY_QUIET_START_HOUR, hour)
            .putInt(KEY_QUIET_START_MINUTE, minute)
            .apply()
        scheduleAllReminders(context)
    }

    fun getQuietEndTime(context: Context): Pair<Int, Int> {
        val prefs = getPrefs(context)
        return Pair(prefs.getInt(KEY_QUIET_END_HOUR, 7), prefs.getInt(KEY_QUIET_END_MINUTE, 0))
    }

    fun setQuietEndTime(context: Context, hour: Int, minute: Int) {
        getPrefs(context).edit()
            .putInt(KEY_QUIET_END_HOUR, hour)
            .putInt(KEY_QUIET_END_MINUTE, minute)
            .apply()
        scheduleAllReminders(context)
    }

    fun getRecommendedIntakeMl(context: Context): Double {
        return getPrefs(context).getFloat(KEY_RECOMMENDED_ML, 250f).toDouble()
    }

    fun setRecommendedIntakeMl(context: Context, ml: Double) {
        getPrefs(context).edit().putFloat(KEY_RECOMMENDED_ML, ml.toFloat()).apply()
    }

    // --- Slot Calculation (verbatim port of iOS rebuildSlots) ---

    fun rebuildSlots(context: Context): List<ReminderSlot> {
        val (startH, startM) = getStartTime(context)
        val (endH, endM) = getEndTime(context)
        val interval = maxOf(15, getIntervalMinutes(context))
        val quietEnabled = isQuietHoursEnabled(context)
        val (qStartH, qStartM) = getQuietStartTime(context)
        val (qEndH, qEndM) = getQuietEndTime(context)

        var startTotal = startH * 60 + startM
        val endTotal = endH * 60 + endM
        val slots = mutableListOf<ReminderSlot>()

        if (startTotal <= endTotal) {
            while (startTotal <= endTotal) {
                val h = startTotal / 60
                val m = startTotal % 60
                val isQuiet = quietEnabled && isInQuietHours(h, m, qStartH, qStartM, qEndH, qEndM)
                if (!isQuiet) {
                    slots.add(ReminderSlot(hour = h, minute = m, isEnabled = true))
                }
                startTotal += interval
            }
        }

        return if (slots.isNotEmpty()) slots else listOf(
            ReminderSlot(hour = 9, minute = 0),
            ReminderSlot(hour = 12, minute = 0),
            ReminderSlot(hour = 15, minute = 0),
            ReminderSlot(hour = 18, minute = 0),
            ReminderSlot(hour = 20, minute = 30)
        )
    }

    fun isInQuietHours(
        hour: Int, minute: Int,
        qStartH: Int, qStartM: Int,
        qEndH: Int, qEndM: Int
    ): Boolean {
        val t = hour * 60 + minute
        val s = qStartH * 60 + qStartM
        val e = qEndH * 60 + qEndM

        return if (s <= e) {
            t in s until e
        } else {
            // Spans midnight (e.g. 22:00 -> 07:00)
            t >= s || t < e
        }
    }

    // --- Next Reminder Calculation ---

    fun getNextReminderTime(context: Context): Calendar? {
        if (!isNotificationsEnabled(context) || !hasNotificationPermission(context)) {
            return null
        }

        val slots = rebuildSlots(context).filter { it.isEnabled }
        if (slots.isEmpty()) return null

        val now = Calendar.getInstance()
        val currentTotal = now.get(Calendar.HOUR_OF_DAY) * 60 + now.get(Calendar.MINUTE)

        val sorted = slots.sortedBy { it.hour * 60 + it.minute }

        // Later today
        for (slot in sorted) {
            if ((slot.hour * 60 + slot.minute) > currentTotal) {
                val cal = Calendar.getInstance().apply {
                    set(Calendar.HOUR_OF_DAY, slot.hour)
                    set(Calendar.MINUTE, slot.minute)
                    set(Calendar.SECOND, 0)
                    set(Calendar.MILLISECOND, 0)
                }
                return cal
            }
        }

        // Tomorrow's first slot
        val first = sorted.first()
        val tomorrow = Calendar.getInstance().apply {
            add(Calendar.DAY_OF_YEAR, 1)
            set(Calendar.HOUR_OF_DAY, first.hour)
            set(Calendar.MINUTE, first.minute)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        return tomorrow
    }

    fun getNextReminderFormatted(context: Context): String {
        if (!isNotificationsEnabled(context)) {
            return context.getString(R.string.reminder_status_disabled)
        }
        if (!hasNotificationPermission(context)) {
            return context.getString(R.string.reminder_status_unauthorized)
        }
        val next = getNextReminderTime(context) ?: return context.getString(R.string.reminder_status_none)

        val now = Calendar.getInstance()
        val isToday = next.get(Calendar.YEAR) == now.get(Calendar.YEAR) &&
                next.get(Calendar.DAY_OF_YEAR) == now.get(Calendar.DAY_OF_YEAR)

        val timeFormat = SimpleDateFormat("HH:mm", Locale.getDefault())
        val timeStr = timeFormat.format(next.time)

        return if (isToday) {
            context.getString(R.string.reminder_today_at, timeStr)
        } else {
            context.getString(R.string.reminder_tomorrow_at, timeStr)
        }
    }

    // --- AlarmManager Scheduling ---

    fun scheduleAllReminders(
        context: Context,
        dogName: String? = null,
        dailyGoalMl: Double? = null
    ) {
        createNotificationChannel(context)

        if (!isNotificationsEnabled(context) || !hasNotificationPermission(context)) {
            cancelAllReminders(context)
            return
        }

        val slots = rebuildSlots(context).filter { it.isEnabled }
        if (slots.isEmpty()) {
            cancelAllReminders(context)
            return
        }

        // Update recommended ml if goal provided
        if (dailyGoalMl != null && dailyGoalMl > 0) {
            val perSlot = (dailyGoalMl / slots.size).coerceIn(150.0, 500.0)
            setRecommendedIntakeMl(context, perSlot)
        }

        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
        val intakeMl = getRecommendedIntakeMl(context)
        val dName = dogName ?: context.getString(R.string.dog_default_companion)

        // Cancel previous alarms
        cancelAllReminders(context)

        for ((index, slot) in slots.withIndex()) {
            val targetCal = Calendar.getInstance().apply {
                set(Calendar.HOUR_OF_DAY, slot.hour)
                set(Calendar.MINUTE, slot.minute)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
                // If this slot already passed today, schedule for tomorrow
                if (before(Calendar.getInstance())) {
                    add(Calendar.DAY_OF_YEAR, 1)
                }
            }

            val intent = Intent(context, ReminderReceiver::class.java).apply {
                putExtra(EXTRA_DOG_NAME, dName)
                putExtra(EXTRA_RECOMMENDED_ML, intakeMl)
                putExtra(EXTRA_SLOT_HOUR, slot.hour)
                putExtra(EXTRA_SLOT_MINUTE, slot.minute)
            }

            val pendingIntent = PendingIntent.getBroadcast(
                context,
                ALARM_REQUEST_CODE_BASE + index,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    if (alarmManager.canScheduleExactAlarms()) {
                        alarmManager.setExactAndAllowWhileIdle(
                            AlarmManager.RTC_WAKEUP,
                            targetCal.timeInMillis,
                            pendingIntent
                        )
                    } else {
                        alarmManager.setAndAllowWhileIdle(
                            AlarmManager.RTC_WAKEUP,
                            targetCal.timeInMillis,
                            pendingIntent
                        )
                    }
                } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    alarmManager.setAndAllowWhileIdle(
                        AlarmManager.RTC_WAKEUP,
                        targetCal.timeInMillis,
                        pendingIntent
                    )
                } else {
                    alarmManager.set(
                        AlarmManager.RTC_WAKEUP,
                        targetCal.timeInMillis,
                        pendingIntent
                    )
                }
            } catch (e: SecurityException) {
                // Fallback to standard inexact alarm if background scheduling is restricted
                alarmManager.set(
                    AlarmManager.RTC_WAKEUP,
                    targetCal.timeInMillis,
                    pendingIntent
                )
            }
        }
    }

    fun cancelAllReminders(context: Context) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
        for (i in 0..20) {
            val intent = Intent(context, ReminderReceiver::class.java)
            val pendingIntent = PendingIntent.getBroadcast(
                context,
                ALARM_REQUEST_CODE_BASE + i,
                intent,
                PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE
            )
            if (pendingIntent != null) {
                alarmManager.cancel(pendingIntent)
                pendingIntent.cancel()
            }
        }
    }
}
