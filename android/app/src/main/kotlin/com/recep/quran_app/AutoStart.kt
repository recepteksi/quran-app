package com.recep.quran_app

import android.content.Context
import android.content.Intent
import android.graphics.PixelFormat
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.view.Gravity
import android.view.View
import android.view.WindowManager

/**
 * Opening the app when the car starts (off until the user turns it on).
 *
 * - Cold boot: [BootReceiver].
 * - Ignition on after a sleep (most head units only suspend): [WatchService]
 *   hears the screen turning on.
 *
 * Android 10+ lets a background app open a screen only with "display over
 * other apps" ([canOpen]); the settings page asks for it.
 */
object AutoStart {
    private const val PREFS = "quran_autostart"
    private const val KEY_ENABLED = "enabled"
    private const val KEY_CHANNEL = "channel"
    private const val KEY_NOTICE = "notice"

    private fun prefs(c: Context) = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun enabled(c: Context): Boolean = prefs(c).getBoolean(KEY_ENABLED, false)

    /** The notification's words, in the user's language (sent by the Dart side). */
    fun channel(c: Context): String = prefs(c).getString(KEY_CHANNEL, null) ?: "Auto start"

    fun notice(c: Context): String = prefs(c).getString(KEY_NOTICE, null) ?: "Opens the Quran when the car starts"

    fun set(c: Context, on: Boolean, channel: String?, notice: String?) {
        val e = prefs(c).edit().putBoolean(KEY_ENABLED, on)
        if (!channel.isNullOrEmpty()) e.putString(KEY_CHANNEL, channel)
        if (!notice.isNullOrEmpty()) e.putString(KEY_NOTICE, notice)
        e.apply()
        if (on) startWatcher(c) else c.stopService(Intent(c, WatchService::class.java))
    }

    fun canOpen(c: Context): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.Q || Settings.canDrawOverlays(c)

    fun state(c: Context): Map<String, Boolean> = mapOf("enabled" to enabled(c), "canOpen" to canOpen(c))

    /** The system page for "display over other apps" (this app's, or the list). */
    fun permissionIntents(c: Context): List<Intent> = listOf(
        Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:${c.packageName}")),
        Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION),
    )

    fun startWatcher(c: Context) {
        if (!enabled(c)) return
        try {
            val i = Intent(c, WatchService::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) c.startForegroundService(i) else c.startService(i)
        } catch (_: Exception) {
            // Not allowed right now; the next boot or app launch tries again.
        }
    }

    fun openApp(c: Context) {
        if (!enabled(c)) return
        val app = c.applicationContext
        val launch = {
            try {
                app.startActivity(
                    Intent(app, MainActivity::class.java)
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_REORDER_TO_FRONT)
                )
            } catch (_: Exception) {
                // Blocked by background-start limits (permission missing).
            }
        }
        // Android 15+ honours "display over other apps" for background starts only while the
        // app has a visible window: an invisible 1-px overlay is shown around the launches.
        // Head units often bring their own launcher up a few seconds after waking and cover the
        // app, so the launch is repeated; a repeat while the app is in front changes nothing.
        val anchor = addAnchor(app)
        val main = Handler(Looper.getMainLooper())
        for (delay in RETRY_DELAYS_MS) main.postDelayed(launch, delay)
        if (anchor != null) main.postDelayed({ removeAnchor(app, anchor) }, RETRY_DELAYS_MS.last() + 1500)
    }

    private val RETRY_DELAYS_MS = longArrayOf(300, 3000, 7000)

    private fun addAnchor(c: Context): View? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O || !Settings.canDrawOverlays(c)) return null
        return try {
            val view = View(c)
            val params = WindowManager.LayoutParams(
                1, 1,
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE,
                PixelFormat.TRANSPARENT,
            ).apply { gravity = Gravity.TOP or Gravity.START }
            c.getSystemService(WindowManager::class.java).addView(view, params)
            view
        } catch (_: Exception) {
            null
        }
    }

    private fun removeAnchor(c: Context, view: View) {
        try {
            c.getSystemService(WindowManager::class.java).removeView(view)
        } catch (_: Exception) {}
    }
}
