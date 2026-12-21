package com.antigravity.budget.budget_app

import android.content.Intent
import android.view.InputDevice
import android.view.MotionEvent
import android.view.ViewConfiguration
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        /** Экран, который открыть, — из плитки (BudgetTileService). */
        const val EXTRA_ROUTE = "budget.route"
        private val ROUTES = setOf(WearBudget.EXPENSE_ROUTE)
    }

    private var phoneBridge: WearPhoneBridge? = null
    private var rotaryChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        phoneBridge = WearPhoneBridge(applicationContext, messenger)
        rotaryChannel = MethodChannel(messenger, "budget/rotary").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "tick" -> result.success(window.decorView.performHapticFeedback(RotaryHaptics.tick))
                    "limit" -> result.success(window.decorView.performHapticFeedback(RotaryHaptics.limit))
                    else -> result.notImplemented()
                }
            }
        }
    }

    override fun onStart() {
        super.onStart()
        phoneBridge?.attach()
    }

    override fun onStop() {
        phoneBridge?.detach()
        super.onStop()
    }

    /**
     * Плитка открывает приложение сразу на нужном экране. Её запуск передаёт только extras,
     * а не deep link, поэтому маршрут берём сами — и только из известных.
     */
    override fun getInitialRoute(): String? = routeOf(intent) ?: super.getInitialRoute()

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        routeOf(intent)?.let { flutterEngine?.navigationChannel?.pushRouteInformation(it) }
    }

    private fun routeOf(intent: Intent?): String? = intent?.getStringExtra(EXTRA_ROUTE)?.takeIf { it in ROUTES }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        phoneBridge?.dispose()
        phoneBridge = null
        rotaryChannel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    /**
     * Flutter не обрабатывает вращение коронки и безеля (SOURCE_ROTARY_ENCODER) —
     * передаём его в Dart: там прокрутка и вибрация (RotaryInput в lib/wear/widgets/wear_page.dart).
     */
    override fun dispatchGenericMotionEvent(event: MotionEvent): Boolean {
        val channel = rotaryChannel
        if (channel != null &&
            event.action == MotionEvent.ACTION_SCROLL &&
            event.isFromSource(InputDevice.SOURCE_ROTARY_ENCODER)
        ) {
            val pixels = -event.getAxisValue(MotionEvent.AXIS_SCROLL) *
                ViewConfiguration.get(this).scaledVerticalScrollFactor
            val density = resources.displayMetrics.density
            channel.invokeMethod("scroll", (pixels / density).toDouble())
            return true
        }
        return super.dispatchGenericMotionEvent(event)
    }
}
