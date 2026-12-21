package com.southsft.todapp

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Color
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONException
import org.json.JSONObject

/**
 * The AI add widget: one button. ClipboardAddActivity (invisible) reads the
 * copied text; Dart adds it in the background, read by AI, and posts a
 * notification. The app itself does not open. Follows the app's dark mode and
 * accent colour from the Today widget's snapshot.
 */
class QuickAddWidgetProvider : HomeWidgetProvider() {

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

    private fun build(
        context: Context,
        manager: AppWidgetManager,
        widgetId: Int,
        data: SharedPreferences,
    ): RemoteViews {
        val snap = try {
            JSONObject(data.getString(TodayWidgetProvider.SNAPSHOT_KEY, null) ?: "{}")
        } catch (e: JSONException) {
            JSONObject()
        }
        val dark = snap.optBoolean("dark", false)
        val accent = try {
            Color.parseColor(snap.optString("accent", "#FFB31A"))
        } catch (e: IllegalArgumentException) {
            Color.rgb(0xFF, 0xB3, 0x1A)
        }
        val label = snap.optJSONObject("labels")?.optString("aiAdd").orEmpty()
        val width = manager.getAppWidgetOptions(widgetId)
            .getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 110)

        val v = RemoteViews(context.packageName, R.layout.quick_add_widget)
        v.setInt(R.id.quick_root, "setBackgroundResource",
            if (dark) R.drawable.widget_bg_dark else R.drawable.widget_bg_light)
        v.setInt(R.id.quick_icon, "setBackgroundResource",
            if (dark) R.drawable.widget_add_bg_dark else R.drawable.widget_add_bg_light)
        v.setInt(R.id.quick_icon, "setColorFilter", accent)
        if (label.isNotEmpty()) {
            v.setTextViewText(R.id.quick_label, label)
            v.setContentDescription(R.id.quick_root, label)
        }
        v.setTextColor(R.id.quick_label,
            if (dark) Color.rgb(0xED, 0xED, 0xED) else Color.rgb(0x1F, 0x1F, 0x1F))
        // One cell wide: just the button.
        v.setViewVisibility(R.id.quick_label, if (width < 100) View.GONE else View.VISIBLE)
        // An invisible screen reads the clipboard; the rest runs in the
        // background (see ClipboardAddActivity), so the app never opens.
        v.setOnClickPendingIntent(R.id.quick_root, PendingIntent.getActivity(
            context, 0,
            Intent(context, ClipboardAddActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_NO_ANIMATION),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        ))
        return v
    }
}
