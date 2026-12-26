package com.poppy.app.poppy

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val WIDGET_CHANNEL = "com.pawket.app/widget"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WIDGET_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "updateWidget" -> {
                        val moneyLeft = call.argument<String>("moneyLeft") ?: "₱0"
                        val toBuyTotal = call.argument<String>("toBuyTotal") ?: "₱0"
                        val itemsLeft = call.argument<Int>("itemsLeft") ?: 0
                        getSharedPreferences(
                            PawketWidgetProvider.PREFS_NAME,
                            Context.MODE_PRIVATE,
                        ).edit()
                            .putString(PawketWidgetProvider.KEY_MONEY_LEFT, moneyLeft)
                            .putString(PawketWidgetProvider.KEY_TO_BUY, toBuyTotal)
                            .putInt(PawketWidgetProvider.KEY_ITEMS_LEFT, itemsLeft)
                            .apply()
                        PawketWidgetProvider.updateAllWidgets(this)
                        result.success(null)
                    }

                    "requestPinWidget" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            val manager = AppWidgetManager.getInstance(this)
                            if (manager.isRequestPinAppWidgetSupported) {
                                val provider = ComponentName(
                                    this,
                                    PawketWidgetProvider::class.java,
                                )
                                val requested = manager.requestPinAppWidget(
                                    provider,
                                    null,
                                    null,
                                )
                                result.success(requested)
                                return@setMethodCallHandler
                            }
                        }
                        result.success(false)
                    }

                    else -> result.notImplemented()
                }
            }
    }
}
