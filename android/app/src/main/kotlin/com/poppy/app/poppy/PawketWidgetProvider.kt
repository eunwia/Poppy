package com.poppy.app.poppy

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class PawketWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        const val PREFS_NAME = "pawket_home_widget"
        const val KEY_MONEY_LEFT = "money_left"
        const val KEY_TO_BUY = "to_buy"
        const val KEY_ITEMS_LEFT = "items_left"

        fun updateAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val component = ComponentName(context, PawketWidgetProvider::class.java)
            val ids = manager.getAppWidgetIds(component)
            for (id in ids) {
                updateAppWidget(context, manager, id)
            }
        }

        private fun updateAppWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int,
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val moneyLeft = prefs.getString(KEY_MONEY_LEFT, "₱0") ?: "₱0"
            val toBuy = prefs.getString(KEY_TO_BUY, "₱0") ?: "₱0"
            val itemsLeft = prefs.getInt(KEY_ITEMS_LEFT, 0)

            val views = RemoteViews(context.packageName, R.layout.pawket_widget)
            views.setTextViewText(R.id.widget_money_left, moneyLeft)
            views.setTextViewText(R.id.widget_to_buy, "To buy: $toBuy")
            views.setTextViewText(
                R.id.widget_items_left,
                if (itemsLeft == 1) "1 item left" else "$itemsLeft items left",
            )

            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val pendingIntent = PendingIntent.getActivity(
                context,
                0,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
