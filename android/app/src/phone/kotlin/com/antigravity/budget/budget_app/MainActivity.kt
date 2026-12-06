package com.antigravity.budget.budget_app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var watchBridge: PhoneWatchBridge? = null
    private var updateInstaller: AppUpdateInstaller? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        watchBridge = PhoneWatchBridge(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        updateInstaller = AppUpdateInstaller(this, flutterEngine.dartExecutor.binaryMessenger)
    }

    // Траты с часов слушаем, пока приложение на экране; пришедшие в фоне
    // Dart-часть заберёт при возвращении в приложение.
    override fun onStart() {
        super.onStart()
        watchBridge?.attach()
    }

    override fun onStop() {
        watchBridge?.detach()
        super.onStop()
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        watchBridge?.dispose()
        watchBridge = null
        updateInstaller?.dispose()
        updateInstaller = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
