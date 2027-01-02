package com.appsaventura.just_gulp

import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Logs a drink when the button on the home widget is tapped. */
class DrinkReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val amount = intent.getIntExtra(AMOUNT, 0)
        if (amount > 0) BackgroundWork.start(context, listOf("drink", "$amount"), goAsync())
    }

    companion object {
        private const val AMOUNT = "amount"

        fun intentFor(context: Context, amountMl: Int): PendingIntent =
            PendingIntent.getBroadcast(
                context,
                0,
                Intent(context, DrinkReceiver::class.java).putExtra(AMOUNT, amountMl),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
    }
}
