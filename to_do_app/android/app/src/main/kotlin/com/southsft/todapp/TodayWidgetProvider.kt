package com.southsft.todapp

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Color
import android.net.Uri
import android.os.Bundle
import android.text.SpannableString
import android.text.Spanned
import android.text.style.StrikethroughSpan
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONException
import org.json.JSONObject

/**
 * The Today widget. Draws the snapshot the app writes under `today_snapshot`
 * (see lib/services/widget_service.dart): today's and tomorrow's rows, each day
 * with its start and end instant, so the right day shows after midnight even
 * if the app has not run. All times and labels arrive formatted; nothing here
 * deals with time zones or languages.
 *
 * Taps:
 * - tick box: runs Dart in the background (`todoapp://toggle?...`), no app;
 * - task name: opens the app on that task (`todoapp://open?id=...`);
 * - +: opens the new-task sheet (`todoapp://new`); the header opens the app.
 */
class TodayWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (id in appWidgetIds) {
            appWidgetManager.updateAppWidget(id, build(context, appWidgetManager, id, widgetData))
        }
    }

    /** Resized: fewer rows when short, no times when narrow. */
    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        val data = HomeWidgetPlugin.getData(context)
        appWidgetManager.updateAppWidget(appWidgetId, build(context, appWidgetManager, appWidgetId, data))
    }

    private data class Row(
        val row: Int, val check: Int, val prio: Int, val name: Int, val repeat: Int, val time: Int,
    )

    private val rowIds = listOf(
        Row(R.id.row0, R.id.check0, R.id.prio0, R.id.name0, R.id.repeat0, R.id.time0),
        Row(R.id.row1, R.id.check1, R.id.prio1, R.id.name1, R.id.repeat1, R.id.time1),
        Row(R.id.row2, R.id.check2, R.id.prio2, R.id.name2, R.id.repeat2, R.id.time2),
        Row(R.id.row3, R.id.check3, R.id.prio3, R.id.name3, R.id.repeat3, R.id.time3),
        Row(R.id.row4, R.id.check4, R.id.prio4, R.id.name4, R.id.repeat4, R.id.time4),
        Row(R.id.row5, R.id.check5, R.id.prio5, R.id.name5, R.id.repeat5, R.id.time5),
        Row(R.id.row6, R.id.check6, R.id.prio6, R.id.name6, R.id.repeat6, R.id.time6),
        Row(R.id.row7, R.id.check7, R.id.prio7, R.id.name7, R.id.repeat7, R.id.time7),
    )

    private fun build(
        context: Context,
        manager: AppWidgetManager,
        widgetId: Int,
        data: SharedPreferences,
    ): RemoteViews {
        val snap = try {
            JSONObject(data.getString(SNAPSHOT_KEY, null) ?: "{}")
        } catch (e: JSONException) {
            JSONObject()
        }
        val labels = snap.optJSONObject("labels") ?: JSONObject()
        val dark = snap.optBoolean("dark", false)
        val accent = parseColor(snap.optString("accent"), Color.rgb(0xFF, 0xB3, 0x1A))
        val text = if (dark) Color.rgb(0xED, 0xED, 0xED) else Color.rgb(0x1F, 0x1F, 0x1F)
        val muted = if (dark) Color.rgb(0xA0, 0xA0, 0xA0) else Color.rgb(0x6B, 0x6B, 0x6B)
        val style = snap.optString("style", "Compact")
        val minimal = style == "Minimal"
        val expanded = style == "Expanded"

        // The day showing: the latest one that has started.
        val now = System.currentTimeMillis()
        val days = snap.optJSONArray("days") ?: JSONArray()
        var day: JSONObject? = if (days.length() > 0) days.getJSONObject(0) else null
        for (i in 0 until days.length()) {
            val d = days.getJSONObject(i)
            if (d.optLong("start") <= now) day = d
        }
        val dayKey = day?.optString("key") ?: ""

        val tasks = snap.optJSONArray("tasks") ?: JSONArray()
        val all = (0 until tasks.length()).map { tasks.getJSONObject(it) }
            .filter { it.optString("day") == dayKey }
        val open = all.count { !it.optBoolean("done") }
        // Open low-priority tasks hidden by "Show Priority Tasks Only".
        val hidden = day?.optInt("hiddenOpen", 0) ?: 0
        val hiddenLabel = labels.optString("hiddenLow", "%d").replace("%d", hidden.toString())
        val shown = all.filter { snap.optBoolean("showCompleted") || !it.optBoolean("done") }

        // Size in dp (portrait: min width, max height).
        val opts = manager.getAppWidgetOptions(widgetId)
        val width = opts.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 250)
        val height = opts.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 110)
        val rowHeight = if (expanded) 44 else 36
        val headerHeight = if (minimal) 44 else 60
        val fit = ((height - headerHeight - 24) / rowHeight).coerceAtLeast(1)
        val maxRows = minOf(snap.optInt("maxRows", 5), fit, rowIds.size)
        val narrow = width < 180

        val v = RemoteViews(context.packageName, R.layout.today_widget)
        v.setInt(R.id.widget_root, "setBackgroundResource",
            if (dark) R.drawable.widget_bg_dark else R.drawable.widget_bg_light)

        // Header.
        v.setTextViewText(R.id.title, day?.optString("title") ?: "")
        v.setTextColor(R.id.title, text)
        v.setViewVisibility(R.id.title, if (minimal) View.GONE else View.VISIBLE)
        v.setTextViewText(R.id.count, when {
            open == 0 && hidden > 0 -> hiddenLabel
            all.isEmpty() -> ""
            open == 0 -> labels.optString("allDone")
            else -> labels.optString("left", "%d").replace("%d", open.toString())
        })
        v.setTextColor(R.id.count, if (minimal) text else muted)
        v.setOnClickPendingIntent(R.id.header, launch(context, null))

        v.setInt(R.id.add, "setBackgroundResource",
            if (dark) R.drawable.widget_add_bg_dark else R.drawable.widget_add_bg_light)
        v.setInt(R.id.add, "setColorFilter", accent)
        labels.optString("addTask").takeIf { it.isNotEmpty() }?.let {
            v.setContentDescription(R.id.add, it)
        }
        v.setOnClickPendingIntent(R.id.add, launch(context, "todoapp://new"))

        // Nothing to show.
        val empty = shown.isEmpty()
        v.setViewVisibility(R.id.empty, if (empty) View.VISIBLE else View.GONE)
        v.setViewVisibility(R.id.rows, if (empty) View.GONE else View.VISIBLE)
        v.setTextViewText(R.id.empty,
            when {
                open == 0 && hidden > 0 -> hiddenLabel
                all.isEmpty() -> labels.optString("empty")
                else -> labels.optString("allDone")
            })
        v.setTextColor(R.id.empty, muted)

        val nameSize = if (expanded) 16f else 14f
        rowIds.forEachIndexed { i, r ->
            val t = if (i < maxRows) shown.getOrNull(i) else null
            v.setViewVisibility(r.row, if (t == null) View.GONE else View.VISIBLE)
            if (t == null) return@forEachIndexed

            val id = t.optString("id")
            val name = t.optString("name")
            val done = t.optBoolean("done")
            val overdue = t.optBoolean("overdue")

            // Tick box.
            v.setImageViewResource(r.check,
                if (done) R.drawable.ic_widget_checked else R.drawable.ic_widget_unchecked)
            v.setInt(r.check, "setColorFilter", if (done) accent else muted)
            val action = labels.optString(if (done) "untick" else "tick")
            v.setContentDescription(r.check, if (action.isEmpty()) name else "$action: $name")
            v.setOnClickPendingIntent(r.check, HomeWidgetBackgroundIntent.getBroadcast(
                context,
                Uri.parse("todoapp://toggle?id=${Uri.encode(id)}&day=$dayKey&done=${!done}"),
            ))

            // Priority strip.
            v.setViewVisibility(r.prio, if (minimal) View.GONE else View.VISIBLE)
            v.setInt(r.prio, "setBackgroundColor", priorityColor(t.optString("priority")))

            // Name, struck through when done.
            val label = SpannableString(name)
            if (done) {
                label.setSpan(StrikethroughSpan(), 0, label.length, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE)
            }
            v.setTextViewText(r.name, label)
            v.setTextColor(r.name, if (done) muted else text)
            v.setTextViewTextSize(r.name, TypedValue.COMPLEX_UNIT_SP, nameSize)
            v.setOnClickPendingIntent(r.name, launch(context, "todoapp://open?id=${Uri.encode(id)}"))

            v.setViewVisibility(r.repeat,
                if (t.optBoolean("repeat") && !minimal && !narrow) View.VISIBLE else View.GONE)

            // Time (or "Overdue · 15 Dec").
            val time = t.optString("time")
            v.setTextViewText(r.time, time)
            v.setTextColor(r.time, if (overdue) Color.rgb(0xE5, 0x48, 0x4D) else muted)
            v.setViewVisibility(r.time,
                if (time.isEmpty() || narrow || minimal) View.GONE else View.VISIBLE)
        }
        return v
    }

    private fun launch(context: Context, link: String?) =
        HomeWidgetLaunchIntent.getActivity(
            context, MainActivity::class.java, link?.let { Uri.parse(it) },
        )

    private fun priorityColor(p: String) = when (p) {
        "High" -> Color.rgb(0xE5, 0x48, 0x4D)
        "Medium" -> Color.rgb(0xFF, 0xB3, 0x1A)
        else -> Color.rgb(0x30, 0xA4, 0x6C)
    }

    private fun parseColor(hex: String, fallback: Int) = try {
        if (hex.isEmpty()) fallback else Color.parseColor(hex)
    } catch (e: IllegalArgumentException) {
        fallback
    }

    companion object {
        const val SNAPSHOT_KEY = "today_snapshot"
    }
}
