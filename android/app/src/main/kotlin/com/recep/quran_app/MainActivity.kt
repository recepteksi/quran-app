package com.recep.quran_app

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/**
 * Channel `quran_app/update`: `check(url, force)` runs [Updater.check] off the main thread.
 * Channel `quran_app/autostart`: `read`, `set(enabled, channel, notice)` and `openPermission`
 * for opening when the car starts ([AutoStart]).
 */
class MainActivity : FlutterActivity() {
    private val worker = Executors.newSingleThreadExecutor()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        AutoStart.startWatcher(this) // back after the app was updated or stopped
    }

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "quran_app/autostart").setMethodCallHandler { call, result ->
            when (call.method) {
                "read" -> result.success(AutoStart.state(this))
                "set" -> {
                    AutoStart.set(
                        this,
                        call.argument<Boolean>("enabled") == true,
                        call.argument<String>("channel"),
                        call.argument<String>("notice"),
                    )
                    result.success(AutoStart.state(this))
                }
                "openPermission" -> result.success(AutoStart.permissionIntents(this).any { open(it) })
                else -> result.notImplemented()
            }
        }
        MethodChannel(engine.dartExecutor.binaryMessenger, "quran_app/update").setMethodCallHandler { call, result ->
            when (call.method) {
                "check" -> {
                    val url = call.argument<String>("url") ?: ""
                    val force = call.argument<Boolean>("force") ?: false
                    worker.execute {
                        val r = Updater.check(applicationContext, url, force)
                        runOnUiThread { result.success(r) }
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun open(i: Intent): Boolean = try {
        startActivity(i)
        true
    } catch (_: Exception) {
        false
    }
}
