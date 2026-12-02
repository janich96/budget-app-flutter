import Flutter
import Foundation
import WatchConnectivity

/// Связь iPhone с Apple Watch (WatchConnectivity). Dart-часть — lib/features/watch/phone_watch_bridge.dart,
/// приложение для часов — ios/BudgetWatch.
///
/// * Снимок бюджета уходит часам через application context: часы всегда получают
///   последнюю версию, даже если были не на связи.
/// * Траты с часов приходят через `transferUserInfo` (очередь с гарантированной доставкой),
///   в том числе когда приложение на iPhone в фоне. Они сохраняются здесь, в UserDefaults,
///   пока Dart-часть не запишет их в бюджет и не подтвердит (`ackExpense`).
final class WatchBridge: NSObject, WCSessionDelegate {
  static let shared = WatchBridge()

  private static let pendingKey = "watch_pending_expenses"

  private var channel: FlutterMethodChannel?
  private var snapshotJson: String?

  /// Траты с часов, ещё не записанные в бюджет: ID → JSON.
  private var pending: [String: String] {
    get { UserDefaults.standard.dictionary(forKey: Self.pendingKey) as? [String: String] ?? [:] }
    set { UserDefaults.standard.set(newValue, forKey: Self.pendingKey) }
  }

  /// Вызывается при запуске приложения — и обычном, и фоновом (когда часы прислали трату).
  func activate() {
    guard WCSession.isSupported() else { return }
    WCSession.default.delegate = self
    WCSession.default.activate()
  }

  func attach(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "budget/watch", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result: result)
    }
    self.channel = channel
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any]
    switch call.method {
    case "publishSnapshot":
      snapshotJson = args?["json"] as? String ?? ""
      pushSnapshot()
      result(nil)
    case "clearSnapshot":
      snapshotJson = ""
      pushSnapshot()
      result(nil)
    case "pendingExpenses":
      result(pending.map { ["key": $0.key, "json": $0.value] })
    case "ackExpense":
      if let key = args?["key"] as? String {
        var queue = pending
        queue.removeValue(forKey: key)
        pending = queue
        sendAck(key)
      }
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private var canTalkToWatch: Bool {
    guard WCSession.isSupported() else { return false }
    let session = WCSession.default
    return session.activationState == .activated && session.isPaired && session.isWatchAppInstalled
  }

  private func pushSnapshot() {
    guard canTalkToWatch, let json = snapshotJson else { return }
    do {
      // Время в контексте — чтобы часы получили обновление, даже если JSON не изменился.
      try WCSession.default.updateApplicationContext(["snapshot": json, "time": Date().timeIntervalSince1970])
    } catch {
      NSLog("WatchBridge: updateApplicationContext failed: \(error.localizedDescription)")
    }
  }

  private func sendAck(_ id: String) {
    guard canTalkToWatch else { return }
    WCSession.default.transferUserInfo(["ack": id])
  }

  // MARK: - WCSessionDelegate

  func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
    DispatchQueue.main.async { self.pushSnapshot() }
  }

  func sessionDidBecomeInactive(_ session: WCSession) {}

  func sessionDidDeactivate(_ session: WCSession) {
    // Пользователь сменил часы — подключаемся к новым.
    WCSession.default.activate()
  }

  func sessionWatchStateDidChange(_ session: WCSession) {
    DispatchQueue.main.async { self.pushSnapshot() }
  }

  func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
    guard let id = userInfo["id"] as? String, let json = userInfo["expense"] as? String else { return }
    DispatchQueue.main.async {
      var queue = self.pending
      queue[id] = json
      self.pending = queue
      self.channel?.invokeMethod("onExpense", arguments: ["key": id, "json": json])
    }
  }
}
