import Foundation
import WatchConnectivity

/// Данные приложения на часах и связь с iPhone (ios/Runner/WatchBridge.swift).
///
/// * Снимок бюджета приходит в application context и кэшируется — часы показывают
///   последние данные, даже когда iPhone далеко.
/// * Трата уходит на iPhone через `transferUserInfo` и до подтверждения (`ack`) хранится
///   здесь как ожидающая: показанные суммы уже её учитывают.
final class WatchStore: NSObject, ObservableObject, WCSessionDelegate {
  private static let snapshotKey = "snapshot"
  private static let pendingKey = "pending"

  @Published private(set) var baseSnapshot: WatchSnapshot?
  @Published private(set) var pending: [WatchExpense] = []
  @Published private(set) var phoneReachable = false
  /// Только что записанная трата — для подтверждения на экране.
  @Published var lastSaved: WatchExpense?

  private let defaults = UserDefaults.standard
  private let encoder = JSONEncoder()
  private let decoder = JSONDecoder()

  var snapshot: WatchSnapshot? { baseSnapshot?.with(pending: pending) }

  var strings: WatchStrings { WatchStrings(language: baseSnapshot?.locale ?? Locale.current.language.languageCode?.identifier ?? "en") }

  override init() {
    super.init()
    if let json = defaults.string(forKey: Self.snapshotKey) { baseSnapshot = decodeSnapshot(json) }
    if let data = defaults.data(forKey: Self.pendingKey),
       let saved = try? decoder.decode([WatchExpense].self, from: data) {
      pending = saved
    }
    if WCSession.isSupported() {
      WCSession.default.delegate = self
      WCSession.default.activate()
    }
  }

  func category(_ id: String) -> WatchCategory? { snapshot?.categories.first { $0.id == id } }

  /// Записывает трату: сразу учитывает её в суммах и отправляет на iPhone.
  func addExpense(categoryId: String, amount: Double) {
    let id = "watch-\(Int64(Date().timeIntervalSince1970 * 1_000_000))-\(UInt32.random(in: 0...UInt32.max))"
    let expense = WatchExpense(
      id: id,
      categoryId: categoryId,
      amount: amount,
      date: WatchDates.timestamp(Date()),
      comment: nil
    )
    pending.append(expense)
    savePending()
    send(expense)
    lastSaved = expense
  }

  private func send(_ expense: WatchExpense) {
    guard WCSession.isSupported(), WCSession.default.activationState == .activated,
          let data = try? encoder.encode(expense), let json = String(data: data, encoding: .utf8) else { return }
    // transferUserInfo — очередь с гарантированной доставкой: система отправит трату,
    // когда iPhone будет доступен, даже если приложение на часах уже закрыто.
    WCSession.default.transferUserInfo(["id": expense.id, "expense": json])
  }

  private func apply(context: [String: Any]) {
    guard let json = context["snapshot"] as? String else { return }
    DispatchQueue.main.async {
      if json.isEmpty {
        // На iPhone вышли из аккаунта: показываем «Откройте приложение на iPhone».
        self.baseSnapshot = nil
        self.defaults.removeObject(forKey: Self.snapshotKey)
        return
      }
      guard let snapshot = self.decodeSnapshot(json) else { return }
      self.baseSnapshot = snapshot
      self.defaults.set(json, forKey: Self.snapshotKey)
      // Траты, уже записанные на iPhone, больше не ждут подтверждения.
      let recorded = Set(snapshot.recordIds)
      if self.pending.contains(where: { recorded.contains($0.id) }) {
        self.pending.removeAll { recorded.contains($0.id) }
        self.savePending()
      }
    }
  }

  private func decodeSnapshot(_ json: String) -> WatchSnapshot? {
    guard let data = json.data(using: .utf8) else { return nil }
    return try? decoder.decode(WatchSnapshot.self, from: data)
  }

  private func savePending() {
    if let data = try? encoder.encode(pending) { defaults.set(data, forKey: Self.pendingKey) }
  }

  // MARK: - WCSessionDelegate

  func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
    guard activationState == .activated else { return }
    apply(context: session.receivedApplicationContext)
    DispatchQueue.main.async {
      self.phoneReachable = session.isReachable
      // Если передача потерялась (например, приложение на iPhone переустановили) — отправляем снова.
      // Повтор безопасен: iPhone не записывает одну и ту же трату дважды.
      let inFlight = Set(session.outstandingUserInfoTransfers.compactMap { $0.userInfo["id"] as? String })
      for expense in self.pending where !inFlight.contains(expense.id) {
        self.send(expense)
      }
    }
  }

  func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
    apply(context: applicationContext)
  }

  func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
    guard let id = userInfo["ack"] as? String else { return }
    DispatchQueue.main.async {
      self.pending.removeAll { $0.id == id }
      self.savePending()
    }
  }

  func sessionReachabilityDidChange(_ session: WCSession) {
    DispatchQueue.main.async { self.phoneReachable = session.isReachable }
  }
}
