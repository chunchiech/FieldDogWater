package com.andy.fielddogwater.notifications

import android.app.AlarmManager
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import com.andy.fielddogwater.MainActivity
import com.andy.fielddogwater.R
import java.util.Calendar

class ReminderReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        if (!HydrationReminderManager.isNotificationsEnabled(context) ||
            !HydrationReminderManager.hasNotificationPermission(context)
        ) {
            return
        }

        val dogName = intent.getStringExtra(HydrationReminderManager.EXTRA_DOG_NAME)
            ?: context.getString(R.string.dog_default_companion)
        val recommendedMl = intent.getDoubleExtra(HydrationReminderManager.EXTRA_RECOMMENDED_ML, 250.0).toInt()
        val slotHour = intent.getIntExtra(HydrationReminderManager.EXTRA_SLOT_HOUR, -1)
        val slotMinute = intent.getIntExtra(HydrationReminderManager.EXTRA_SLOT_MINUTE, -1)

        val cal = Calendar.getInstance()
        val currentHour = cal.get(Calendar.HOUR_OF_DAY)

        val (title, body) = when {
            currentHour < 11 -> Pair(
                context.getString(R.string.reminder_morning_title, dogName),
                context.getString(R.string.reminder_morning_body, recommendedMl)
            )
            currentHour < 14 -> Pair(
                context.getString(R.string.reminder_noon_title, dogName),
                context.getString(R.string.reminder_noon_body, recommendedMl)
            )
            currentHour < 18 -> Pair(
                context.getString(R.string.reminder_afternoon_title, dogName),
                context.getString(R.string.reminder_afternoon_body, recommendedMl)
            )
            currentHour < 21 -> Pair(
                context.getString(R.string.reminder_evening_title, dogName),
                context.getString(R.string.reminder_evening_body, recommendedMl)
            )
            else -> Pair(
                context.getString(R.string.reminder_night_title, dogName),
                context.getString(R.string.reminder_night_body, recommendedMl)
            )
        }

        val openAppIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val contentPendingIntent = PendingIntent.getActivity(
            context,
            0,
            openAppIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        HydrationReminderManager.createNotificationChannel(context)

        val notification = NotificationCompat.Builder(context, HydrationReminderManager.CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setContentIntent(contentPendingIntent)
            .setAutoCancel(true)
            .setPriority(NotificationCompat.PRIORITY_DEFAULT)
            .build()

        val notificationManager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        notificationManager.notify(
            if (slotHour >= 0) slotHour * 100 + slotMinute else 1001,
            notification
        )

        // Reschedule this exact slot for tomorrow
        if (slotHour >= 0 && slotMinute >= 0) {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager
            if (alarmManager != null) {
                val nextDayCal = Calendar.getInstance().apply {
                    add(Calendar.DAY_OF_YEAR, 1)
                    set(Calendar.HOUR_OF_DAY, slotHour)
                    set(Calendar.MINUTE, slotMinute)
                    set(Calendar.SECOND, 0)
                    set(Calendar.MILLISECOND, 0)
                }

                val nextIntent = Intent(context, ReminderReceiver::class.java).apply {
                    putExtra(HydrationReminderManager.EXTRA_DOG_NAME, dogName)
                    putExtra(HydrationReminderManager.EXTRA_RECOMMENDED_ML, recommendedMl.toDouble())
                    putExtra(HydrationReminderManager.EXTRA_SLOT_HOUR, slotHour)
                    putExtra(HydrationReminderManager.EXTRA_SLOT_MINUTE, slotMinute)
                }

                val requestCode = 1000 + (slotHour * 60 + slotMinute) % 100
                val nextPendingIntent = PendingIntent.getBroadcast(
                    context,
                    requestCode,
                    nextIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )

                try {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        alarmManager.setExactAndAllowWhileIdle(
                            AlarmManager.RTC_WAKEUP,
                            nextDayCal.timeInMillis,
                            nextPendingIntent
                        )
                    } else {
                        alarmManager.set(
                            AlarmManager.RTC_WAKEUP,
                            nextDayCal.timeInMillis,
                            nextPendingIntent
                        )
                    }
                } catch (e: SecurityException) {
                    alarmManager.set(
                        AlarmManager.RTC_WAKEUP,
                        nextDayCal.timeInMillis,
                        nextPendingIntent
                    )
                }
            }
        }
    }
}
