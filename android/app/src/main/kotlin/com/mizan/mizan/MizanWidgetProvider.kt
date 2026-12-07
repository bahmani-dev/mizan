package com.mizan.mizan

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/** Shows the latest prices the app stored locally. Never contains calculation inputs. */
class MizanWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { id ->
            val empty = context.getString(R.string.mizan_widget_empty)
            val views = RemoteViews(context.packageName, R.layout.mizan_widget).apply {
                setTextViewText(R.id.w_rates, widgetData.getString("w_rates", null) ?: empty)
                setTextViewText(R.id.w_gold, widgetData.getString("w_gold", null) ?: "")
                setTextViewText(R.id.w_updated, widgetData.getString("w_updated", null) ?: "")
                val launch = context.packageManager.getLaunchIntentForPackage(context.packageName)
                if (launch != null) {
                    val pi = PendingIntent.getActivity(
                        context, 0, launch, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
                    )
                    setOnClickPendingIntent(R.id.widget_root, pi)
                }
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
