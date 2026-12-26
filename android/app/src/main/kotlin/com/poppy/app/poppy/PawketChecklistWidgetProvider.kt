package com.poppy.app.poppy

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews
import org.json.JSONArray

class PawketChecklistWidgetProvider : AppWidgetProvider() {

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
        const val KEY_CHECKLIST_TITLE = "checklist_title"
        const val KEY_CHECKLIST_COUNT = "checklist_count"
        const val KEY_CHECKLIST_JSON = "checklist_json"

        private val ROW_IDS = intArrayOf(
            R.id.checklist_row_0,
            R.id.checklist_row_1,
            R.id.checklist_row_2,
            R.id.checklist_row_3,
        )
        private val NAME_IDS = intArrayOf(
            R.id.checklist_name_0,
            R.id.checklist_name_1,
            R.id.checklist_name_2,
            R.id.checklist_name_3,
        )
        private val PRICE_IDS = intArrayOf(
            R.id.checklist_price_0,
            R.id.checklist_price_1,
            R.id.checklist_price_2,
            R.id.checklist_price_3,
        )

        fun updateAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val component = ComponentName(context, PawketChecklistWidgetProvider::class.java)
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
            val prefs = context.getSharedPreferences(
                PawketWidgetProvider.PREFS_NAME,
                Context.MODE_PRIVATE,
            )
            val itemsLeft = prefs.getInt(KEY_CHECKLIST_COUNT, 0)
            val checklistTitle =
                prefs.getString(KEY_CHECKLIST_TITLE, "To Buy · General") ?: "To Buy · General"
            val rawJson = prefs.getString(KEY_CHECKLIST_JSON, "[]") ?: "[]"

            val views = RemoteViews(context.packageName, R.layout.pawket_checklist_widget)
            views.setTextViewText(R.id.checklist_title, checklistTitle)
            views.setTextViewText(R.id.checklist_items_left, "$itemsLeft left")

            val array = try {
                JSONArray(rawJson)
            } catch (_: Exception) {
                JSONArray()
            }

            if (array.length() == 0) {
                views.setViewVisibility(R.id.checklist_empty, View.VISIBLE)
                views.setViewVisibility(R.id.checklist_rows_container, View.GONE)
            } else {
                views.setViewVisibility(R.id.checklist_empty, View.GONE)
                views.setViewVisibility(R.id.checklist_rows_container, View.VISIBLE)
                for (i in 0 until 4) {
                    if (i < array.length()) {
                        val obj = array.getJSONObject(i)
                        views.setViewVisibility(ROW_IDS[i], View.VISIBLE)
                        views.setTextViewText(NAME_IDS[i], obj.optString("name", ""))
                        views.setTextViewText(PRICE_IDS[i], obj.optString("price", ""))
                    } else {
                        views.setViewVisibility(ROW_IDS[i], View.GONE)
                    }
                }
            }

            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val pendingIntent = PendingIntent.getActivity(
                context,
                1,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.checklist_widget_root, pendingIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
