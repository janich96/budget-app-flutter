import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Как можно раньше: iOS может запустить приложение в фоне, чтобы доставить трату с часов.
    WatchBridge.shared.activate()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "WatchBridge") {
      WatchBridge.shared.attach(messenger: registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "Updater") {
      attachUpdaterChannel(messenger: registrar.messenger())
    }
  }

  /// Обновление из приложения (lib/features/update): установленное из App Store или TestFlight
  /// обновляет сам магазин — у такой установки есть чек магазина, у сборки через AltStore
  /// или Sideloadly его нет.
  private func attachUpdaterChannel(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "budget/updater", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "hasStoreReceipt":
        let receipt = Bundle.main.appStoreReceiptURL
        result(receipt.map { FileManager.default.fileExists(atPath: $0.path) } ?? false)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    updaterChannel = channel
  }

  private var updaterChannel: FlutterMethodChannel?
}
