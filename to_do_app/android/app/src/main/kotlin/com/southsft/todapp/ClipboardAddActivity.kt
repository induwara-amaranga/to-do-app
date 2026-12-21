package com.southsft.todapp

import android.app.Activity
import android.content.ClipboardManager
import android.content.Context
import android.net.Uri
import android.os.Bundle
import android.widget.Toast
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import org.json.JSONException
import org.json.JSONObject

/**
 * The AI add widget's tap target: an invisible activity that only exists to
 * read the clipboard (Android 10+ lets only the app in front, with window
 * focus, read it). It hands the text to Dart in the background
 * (`todoapp://aiadd?text=...`, handled by `widgetTapped` in
 * widget_service.dart: AI reads it, the task is saved, a notification says
 * so) and closes at once, so the app itself never opens.
 */
class ClipboardAddActivity : Activity() {
    private var handled = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        @Suppress("DEPRECATION")
        overridePendingTransition(0, 0)
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (!hasFocus || handled) return
        handled = true
        val text = readClipboard().take(MAX_LENGTH)
        val labels = labels()
        if (text.isEmpty()) {
            toast(labels.optString("aiAddNothingCopied").ifEmpty {
                "Nothing copied. Copy some text, then tap AI add."
            })
        } else {
            toast(labels.optString("aiAddInBackground").ifEmpty {
                "Adding with AI… you'll get a notification."
            })
            HomeWidgetBackgroundIntent.getBroadcast(
                this,
                Uri.parse("todoapp://aiadd?text=" + Uri.encode(text)),
            ).send()
        }
        finish()
        @Suppress("DEPRECATION")
        overridePendingTransition(0, 0)
    }

    private fun readClipboard(): String {
        val clipboard = getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
        val clip = clipboard.primaryClip ?: return ""
        if (clip.itemCount == 0) return ""
        return clip.getItemAt(0).coerceToText(this)?.toString()?.trim().orEmpty()
    }

    /** Labels in the app language, written by the app into the widget snapshot. */
    private fun labels(): JSONObject = try {
        val raw = HomeWidgetPlugin.getData(this)
            .getString(TodayWidgetProvider.SNAPSHOT_KEY, null) ?: "{}"
        JSONObject(raw).optJSONObject("labels") ?: JSONObject()
    } catch (e: JSONException) {
        JSONObject()
    }

    private fun toast(message: String) {
        Toast.makeText(applicationContext, message, Toast.LENGTH_SHORT).show()
    }

    companion object {
        /** Same limit as ClipboardTask.maxLength on the Dart side. */
        private const val MAX_LENGTH = 1500
    }
}
