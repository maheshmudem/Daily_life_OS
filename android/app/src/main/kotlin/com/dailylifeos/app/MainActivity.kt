package com.dailylifeos.app

import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private val securityChannel = "com.dailylifeos.app/security"
    private val homeWidgetChannel = "com.dailylifeos.app/home_widget"
    private var widgetChannel: MethodChannel? = null
    private var pendingLaunchAction: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        captureLaunchAction(intent, notifyLive = false)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        captureLaunchAction(intent, notifyLive = true)
    }

    private fun captureLaunchAction(intent: Intent?, notifyLive: Boolean) {
        val fromExtra = intent?.getStringExtra("launch_action")
        val fromUri = intent?.data?.host
        val resolved = fromExtra ?: fromUri
        if (!resolved.isNullOrBlank()) {
            val channel = widgetChannel
            if (notifyLive && channel != null) {
                runOnUiThread {
                    channel.invokeMethod("onLaunchAction", resolved)
                }
            } else {
                pendingLaunchAction = resolved
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, securityChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setSecureScreen" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: false
                        runOnUiThread {
                            if (enabled) {
                                window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                            } else {
                                window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                            }
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        val homeChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, homeWidgetChannel)
        widgetChannel = homeChannel
        homeChannel.setMethodCallHandler { call, result ->
                when (call.method) {
                    "updateWidgetData" -> {
                        val prefs = getSharedPreferences(
                            DailyPulseWidgetProvider.PREFS_NAME,
                            Context.MODE_PRIVATE
                        )
                        prefs.edit()
                            .putInt("momentumPct", call.argument<Int>("momentumPct") ?: 0)
                            .putInt("habitsDone", call.argument<Int>("habitsDone") ?: 0)
                            .putInt("habitsTotal", call.argument<Int>("habitsTotal") ?: 0)
                            .putString(
                                "safeSpendLabel",
                                call.argument<String>("safeSpendLabel") ?: "₹0"
                            )
                            .putString(
                                "nextTaskTitle",
                                call.argument<String>("nextTaskTitle") ?: "Schedule clear"
                            )
                            .putString(
                                "nextTaskTime",
                                call.argument<String>("nextTaskTime") ?: ""
                            )
                            .apply()
                        DailyPulseWidgetProvider.updateAll(applicationContext)
                        QuickCaptureWidgetProvider.updateAll(applicationContext)
                        result.success(null)
                    }
                    "consumeLaunchAction" -> {
                        val action = pendingLaunchAction
                        pendingLaunchAction = null
                        result.success(action)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
