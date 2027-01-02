package com.appsaventura.just_gulp

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import java.time.Instant
import java.time.ZoneId

/**
 * Has the notices and the home widget written again when the time zone, the clock or the
 * language of the phone changes, even with the app closed.
 */
class PhoneChangeReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        watchClockChange(context)
        when (intent.action) {
            // The phone may have changed while it was off, or before it was unlocked.
            Intent.ACTION_BOOT_COMPLETED -> work(context, "start")
            Intent.ACTION_TIMEZONE_CHANGED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_LOCALE_CHANGED,
            CLOCK_CHANGE,
            REFRESH -> refresh(context, intent)
        }
    }

    /**
     * Android ends the app when a foreground broadcast takes over 10 seconds, which a slow phone
     * may need. A broadcast of our own is a background one, which gets 60.
     */
    private fun refresh(context: Context, intent: Intent) {
        if (intent.flags and Intent.FLAG_RECEIVER_FOREGROUND != 0) {
            context.sendBroadcast(Intent(context, PhoneChangeReceiver::class.java).setAction(REFRESH))
        } else {
            work(context, "refresh")
        }
    }

    private fun work(context: Context, change: String) {
        val locales = context.resources.configuration.locales.toLanguageTags()
        BackgroundWork.start(context, listOf(change, locales), goAsync())
    }

    companion object {
        private const val CLOCK_CHANGE = "com.appsaventura.just_gulp.CLOCK_CHANGE"
        private const val REFRESH = "com.appsaventura.just_gulp.REFRESH"

        /**
         * Android tells nobody when daylight saving time starts or ends, so an alarm is set for
         * the next time it does. Alarms are lost when the phone restarts.
         */
        fun watchClockChange(context: Context) {
            val alarms = context.getSystemService(AlarmManager::class.java)
            val alarm = PendingIntent.getBroadcast(
                context,
                0,
                Intent(context, PhoneChangeReceiver::class.java).setAction(CLOCK_CHANGE),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            val change = ZoneId.systemDefault().rules.nextTransition(Instant.now())
            if (change == null) {
                alarms.cancel(alarm)
                return
            }
            val at = change.instant.toEpochMilli()
            // An inexact alarm set months ahead may come very late before Android 12.
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarms.canScheduleExactAlarms()) {
                alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, alarm)
            } else {
                alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, alarm)
            }
        }
    }
}
