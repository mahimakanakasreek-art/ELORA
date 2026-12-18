package com.elora.app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Color
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin
import org.json.JSONObject

object EloraWidgetHelper {
    fun launchIntent(context: Context): PendingIntent {
        val intent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        return PendingIntent.getActivity(
            context,
            0,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    fun applyAppearance(views: RemoteViews, prefs: SharedPreferences) {
        when (prefs.getString("widget_appearance", "Warm Ivory")) {
            "Sage Calm" -> views.setInt(R.id.widget_container, "setBackgroundResource", R.drawable.widget_bg_sage)
            "Midnight Forest" -> {
                views.setInt(R.id.widget_container, "setBackgroundResource", R.drawable.widget_bg_dark)
            }
            else -> views.setInt(R.id.widget_container, "setBackgroundResource", R.drawable.widget_bg_ivory)
        }
    }

    fun primaryTextColor(prefs: SharedPreferences): Int {
        return if (prefs.getString("widget_appearance", "Warm Ivory") == "Midnight Forest") {
            Color.parseColor("#FAF7F2")
        } else {
            Color.parseColor("#1B4332")
        }
    }

    fun secondaryTextColor(prefs: SharedPreferences): Int {
        return if (prefs.getString("widget_appearance", "Warm Ivory") == "Midnight Forest") {
            Color.parseColor("#D8E8D3")
        } else {
            Color.parseColor("#2D3436")
        }
    }
}

class EloraProgressWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val prefs = HomeWidgetPlugin.getData(context)
        val pct = prefs.getInt("daily_percent", 0)
        val done = prefs.getInt("daily_completed", 0)
        val total = prefs.getInt("daily_total", 0)

        for (id in ids) {
            val views = RemoteViews(context.packageName, R.layout.widget_progress).apply {
                EloraWidgetHelper.applyAppearance(this, prefs)
                setTextViewText(R.id.widget_progress_pct, "$pct%")
                setTextViewText(R.id.widget_progress_sub, "$done of $total habits completed")
                setTextColor(R.id.widget_progress_pct, EloraWidgetHelper.primaryTextColor(prefs))
                setTextColor(R.id.widget_progress_sub, EloraWidgetHelper.secondaryTextColor(prefs))
                setOnClickPendingIntent(R.id.widget_container, EloraWidgetHelper.launchIntent(context))
            }
            manager.updateAppWidget(id, views)
        }
    }
}

class EloraStreakWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val prefs = HomeWidgetPlugin.getData(context)
        val streak = prefs.getInt("best_streak", 0)
        val rank = prefs.getString("user_rank", "Bronze") ?: "Bronze"
        val xp = prefs.getInt("user_xp", 0)

        for (id in ids) {
            val views = RemoteViews(context.packageName, R.layout.widget_streak).apply {
                EloraWidgetHelper.applyAppearance(this, prefs)
                setTextViewText(R.id.widget_streak_val, "🔥 $streak days")
                setTextViewText(R.id.widget_streak_rank, "$rank • $xp XP")
                setTextColor(R.id.widget_streak_val, EloraWidgetHelper.primaryTextColor(prefs))
                setTextColor(R.id.widget_streak_rank, EloraWidgetHelper.secondaryTextColor(prefs))
                setOnClickPendingIntent(R.id.widget_container, EloraWidgetHelper.launchIntent(context))
            }
            manager.updateAppWidget(id, views)
        }
    }
}

class EloraCalendarWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val prefs = HomeWidgetPlugin.getData(context)
        val weekJson = prefs.getString("calendar_week_json", "{}") ?: "{}"
        val summary = try {
            val obj = JSONObject(weekJson)
            val days = listOf("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun")
            days.joinToString("  ") { d ->
                val v = obj.optDouble(d, 0.0)
                if (v >= 0.99) "●" else if (v > 0.0) "◐" else "○"
            }
        } catch (_: Exception) {
            "○  ○  ○  ○  ○  ○  ○"
        }

        for (id in ids) {
            val views = RemoteViews(context.packageName, R.layout.widget_calendar).apply {
                EloraWidgetHelper.applyAppearance(this, prefs)
                setTextViewText(R.id.widget_calendar_summary, summary)
                setTextColor(R.id.widget_calendar_summary, EloraWidgetHelper.primaryTextColor(prefs))
                setTextColor(R.id.widget_calendar_sub, EloraWidgetHelper.secondaryTextColor(prefs))
                setOnClickPendingIntent(R.id.widget_container, EloraWidgetHelper.launchIntent(context))
            }
            manager.updateAppWidget(id, views)
        }
    }
}

class EloraChallengeWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val prefs = HomeWidgetPlugin.getData(context)
        val emoji = prefs.getString("challenge_emoji", "🎯") ?: "🎯"
        val name = prefs.getString("challenge_name", "No Active Challenge") ?: "No Active Challenge"
        val pct = prefs.getInt("challenge_percent", 0)
        val daysLeft = prefs.getInt("challenge_days_left", 0)

        for (id in ids) {
            val views = RemoteViews(context.packageName, R.layout.widget_challenge).apply {
                EloraWidgetHelper.applyAppearance(this, prefs)
                setTextViewText(R.id.widget_challenge_title, "$emoji $name")
                setTextViewText(R.id.widget_challenge_sub, "$pct% complete • $daysLeft days left")
                setTextColor(R.id.widget_challenge_title, EloraWidgetHelper.primaryTextColor(prefs))
                setTextColor(R.id.widget_challenge_sub, EloraWidgetHelper.secondaryTextColor(prefs))
                setOnClickPendingIntent(R.id.widget_container, EloraWidgetHelper.launchIntent(context))
            }
            manager.updateAppWidget(id, views)
        }
    }
}

class EloraTrackerWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val prefs = HomeWidgetPlugin.getData(context)
        val emoji = prefs.getString("tracker_emoji", "📊") ?: "📊"
        val name = prefs.getString("tracker_name", "Custom Tracker") ?: "Custom Tracker"
        val today = prefs.getString("tracker_today", "Tap to log today") ?: "Tap to log today"

        for (id in ids) {
            val views = RemoteViews(context.packageName, R.layout.widget_tracker).apply {
                EloraWidgetHelper.applyAppearance(this, prefs)
                setTextViewText(R.id.widget_tracker_name, "$emoji $name")
                setTextViewText(R.id.widget_tracker_value, "Today: $today")
                setTextColor(R.id.widget_tracker_name, EloraWidgetHelper.primaryTextColor(prefs))
                setTextColor(R.id.widget_tracker_value, EloraWidgetHelper.secondaryTextColor(prefs))
                setOnClickPendingIntent(R.id.widget_container, EloraWidgetHelper.launchIntent(context))
            }
            manager.updateAppWidget(id, views)
        }
    }
}
