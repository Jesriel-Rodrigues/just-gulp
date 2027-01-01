package com.appsaventura.just_gulp

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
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
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_TIMEZONE_CHANGED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_LOCALE_CHANGED,
            CLOCK_CHANGE -> refresh(context)
        }
    }

    private fun refresh(context: Context) {
        val locales = context.resources.configuration.locales.toLanguageTags()
        BackgroundWork.start(context, listOf("refresh", locales), goAsync())
    }

    companion object {
        private const val CLOCK_CHANGE = "com.appsaventura.just_gulp.CLOCK_CHANGE"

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
            } else {
                alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, change.instant.toEpochMilli(), alarm)
            }
        }
    }
}
