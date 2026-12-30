package com.appsaventura.just_gulp

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.util.Calendar

/** Shows the water drunk today. The data comes from `home_widget_service.dart`. */
class TodayWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val today = widgetData.getString("day", null) == today()
        val total = widgetData.getString(if (today) "total" else "empty", null)
        val amount = widgetData.getInt("amount", 200)
        val openApp = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
        // Before the first opening there is no code registered to log a drink.
        val drink =
            if (total == null) openApp
            else HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("justgulp://drink?ml=$amount"))

        val views = RemoteViews(context.packageName, R.layout.today_widget).apply {
            setTextViewText(R.id.widget_total, total ?: context.getString(R.string.widget_empty))
            setTextViewText(R.id.widget_goal, widgetData.getString("goal", ""))
            setTextViewText(R.id.widget_button, widgetData.getString("button", null) ?: context.getString(R.string.widget_button))
            setInt(R.id.widget_water, "setImageLevel", if (today) widgetData.getInt("level", 0) else 0)
            setOnClickPendingIntent(R.id.widget_root, openApp)
            setOnClickPendingIntent(R.id.widget_button, drink)
        }
        appWidgetManager.updateAppWidget(appWidgetIds, views)
    }

    private fun today(): String =
        Calendar.getInstance().run {
            "${get(Calendar.YEAR)}-${get(Calendar.MONTH) + 1}-${get(Calendar.DAY_OF_MONTH)}"
        }
}
