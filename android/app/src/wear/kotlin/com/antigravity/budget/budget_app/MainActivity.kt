package com.antigravity.budget.budget_app

import android.view.InputDevice
import android.view.MotionEvent
import android.view.ViewConfiguration
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var phoneBridge: WearPhoneBridge? = null
    private var rotaryChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        phoneBridge = WearPhoneBridge(applicationContext, messenger)
        rotaryChannel = MethodChannel(messenger, "budget/rotary")
    }

    override fun onStart() {
        super.onStart()
        phoneBridge?.attach()
    }

    override fun onStop() {
        phoneBridge?.detach()
        super.onStop()
    }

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
