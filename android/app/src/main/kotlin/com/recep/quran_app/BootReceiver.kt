package com.recep.quran_app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** The car's head unit booted: open the app and listen for later wake-ups (only when turned on). */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (!AutoStart.enabled(context)) return
        AutoStart.startWatcher(context)
        AutoStart.openApp(context)
    }
}
