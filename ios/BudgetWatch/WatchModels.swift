import Foundation

// Формат обмена с iPhone — тот же JSON, что у Wear OS (lib/features/watch/watch_snapshot.dart).

struct WatchCurrency: Codable, Equatable {
  let code: String
  let symbol: String
  let prefix: Bool
}

struct WatchCategory: Codable, Identifiable, Hashable {
  let id: String
  let name: String
  /// RRGGBB
  let color: String
  let limit: Double
  var spent: Double

  var left: Double { ((limit - spent) * 100).rounded() / 100 }
}

struct WatchSavings: Codable, Identifiable, Hashable {
  let id: String
  let name: String
  let color: String
  let balance: Double
  let target: Double
  let pending: Double
}

struct WatchSnapshot: Codable {
  let updatedAt: String
  let locale: String
  let currency: WatchCurrency
  /// yyyy-MM-dd
  let periodStart: String
  let periodEnd: String
  let limit: Double
  var spent: Double
  let balance: Double
  var categories: [WatchCategory]
  let savings: [WatchSavings]
  let recordIds: [String]

  var left: Double { ((limit - spent) * 100).rounded() / 100 }

  var updatedDate: Date? { WatchDates.parseTimestamp(updatedAt) }

  /// Снимок с учётом трат, которые iPhone ещё не подтвердил.
  func with(pending: [WatchExpense]) -> WatchSnapshot {
    let recorded = Set(recordIds)
    guard let start = WatchDates.parseDay(periodStart), let end = WatchDates.parseDay(periodEnd) else { return self }
    var copy = self
    for expense in pending where !recorded.contains(expense.id) {
      guard let date = WatchDates.parseTimestamp(expense.date) else { continue }
      let day = Calendar.current.startOfDay(for: date)
      guard day >= start, day <= end else { continue }
      copy.spent += expense.amount
      if let index = copy.categories.firstIndex(where: { $0.id == expense.categoryId }) {
        copy.categories[index].spent += expense.amount
      }
    }
    return copy
  }
}

struct WatchExpense: Codable, Identifiable, Equatable {
  let id: String
  let categoryId: String
  let amount: Double
  /// ISO 8601, UTC.
  let date: String
  let comment: String?
}

enum WatchDates {
  private static let dayFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.calendar = Calendar(identifier: .gregorian)
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = .current
    formatter.dateFormat = "yyyy-MM-dd"
    return formatter
  }()

  private static let isoFractional: ISO8601DateFormatter = {
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    return formatter
  }()

  private static let iso = ISO8601DateFormatter()

  /// Начало дня в часовом поясе часов.
  static func parseDay(_ value: String) -> Date? { dayFormatter.date(from: value) }

  /// Дата из Dart: `2026-12-02T10:00:00.000Z` или без зоны (`2026-12-02T10:00:00.000` — местное время).
  static func parseTimestamp(_ value: String) -> Date? {
    if let date = isoFractional.date(from: value) ?? iso.date(from: value) { return date }
    let local = DateFormatter()
    local.locale = Locale(identifier: "en_US_POSIX")
    local.timeZone = .current
    for format in ["yyyy-MM-dd'T'HH:mm:ss.SSSSSS", "yyyy-MM-dd'T'HH:mm:ss.SSS", "yyyy-MM-dd'T'HH:mm:ss"] {
      local.dateFormat = format
      if let date = local.date(from: value) { return date }
    }
    return nil
  }

  static func timestamp(_ date: Date) -> String { isoFractional.string(from: date) }
}
