package com.dailylifeos.app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class DailyPulseWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        const val PREFS_NAME = "daily_life_os_widgets"

        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, DailyPulseWidgetProvider::class.java)
            )
            for (id in ids) {
                updateAppWidget(context, manager, id)
            }
        }

        private fun pendingLaunch(context: Context, action: String, reqCode: Int): PendingIntent {
            val intent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra("launch_action", action)
            }
            return PendingIntent.getActivity(
                context,
                reqCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }

        private fun updateAppWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val momentum = prefs.getInt("momentumPct", 0)
            val habitsDone = prefs.getInt("habitsDone", 0)
            val habitsTotal = prefs.getInt("habitsTotal", 4)
            val safeSpend = prefs.getString("safeSpendLabel", "₹1,500") ?: "₹1,500"
            val nextTask = prefs.getString("nextTaskTitle", "Schedule clear for today")
                ?: "Schedule clear for today"

            val views = RemoteViews(context.packageName, R.layout.widget_daily_pulse)
            views.setTextViewText(R.id.widget_momentum_badge, "$momentum% Pulse")
            views.setTextViewText(R.id.widget_safe_spend_value, safeSpend)
            views.setTextViewText(R.id.widget_habits_value, "$habitsDone / $habitsTotal")
            views.setTextViewText(R.id.widget_next_task, nextTask)

            views.setOnClickPendingIntent(
                R.id.widget_pulse_root,
                pendingLaunch(context, "today", 101)
            )
            views.setOnClickPendingIntent(
                R.id.widget_safe_spend_box,
                pendingLaunch(context, "money", 102)
            )
            views.setOnClickPendingIntent(
                R.id.widget_capture_btn,
                pendingLaunch(context, "capture", 103)
            )

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
