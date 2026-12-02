import SwiftUI

/// Budget Tracker для Apple Watch — компаньон приложения на iPhone: остаток периода
/// по категориям, копилки и быстрая запись трат. Данные — через iPhone (WatchConnectivity).
@main
struct BudgetWatchApp: App {
  @StateObject private var store = WatchStore()

  var body: some Scene {
    WindowGroup {
      ContentView()
        .environmentObject(store)
    }
  }
}
