import SwiftUI

/// Строки приложения для часов. Язык — тот же, что выбран в приложении на iPhone.
struct WatchStrings {
  let ru: Bool

  init(language: String) { ru = language == "ru" }

  var leftToSpend: String { ru ? "Осталось" : "Left to spend" }
  var overspent: String { ru ? "Перерасход" : "Overspent" }
  func spentOf(_ spent: String, _ limit: String) -> String { ru ? "\(spent) из \(limit)" : "\(spent) of \(limit)" }
  var addExpense: String { ru ? "Расход" : "Expense" }
  var categories: String { ru ? "Категории" : "Categories" }
  var savings: String { ru ? "Копилки" : "Savings" }
  var balance: String { ru ? "Общий баланс" : "Total balance" }
  func atPeriodEnd(_ amount: String) -> String { ru ? "\(amount) в конце периода" : "\(amount) at period end" }
  func updated(_ time: String) -> String { ru ? "Обновлено в \(time)" : "Updated at \(time)" }
  func waitingForPhone(_ n: Int) -> String { ru ? "Ждут iPhone: \(n)" : "Waiting for iPhone: \(n)" }
  var openOnPhone: String { ru ? "Откройте Budget Tracker на iPhone" : "Open Budget Tracker on your iPhone" }
  var chooseCategory: String { ru ? "Категория" : "Category" }
  var saved: String { ru ? "Записано" : "Saved" }
  var noCategories: String { ru ? "Категорий пока нет — создайте их на iPhone" : "No categories yet — add them on your iPhone" }
  var amount: String { ru ? "Сумма" : "Amount" }
  var decimalSeparator: String { ru ? "," : "." }
}

enum WatchFormat {
  /// Сумма с символом валюты — по тем же правилам, что на телефоне (lib/core/currency/money_format.dart).
  static func money(_ value: Double, _ currency: WatchCurrency, language: String) -> String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    formatter.locale = Locale(identifier: language)
    formatter.maximumFractionDigits = 0
    formatter.minimumFractionDigits = 0
    let digits = formatter.string(from: NSNumber(value: abs(value))) ?? "0"
    let negative = value < 0 && digits.contains(where: { "123456789".contains($0) })
    let sign = negative ? "−" : ""
    if currency.prefix {
      let gap = (currency.symbol.last.map { $0.isASCII && $0.isLetter } ?? false) ? " " : ""
      return "\(sign)\(currency.symbol)\(gap)\(digits)"
    }
    return "\(sign)\(digits) \(currency.symbol)"
  }

  static func period(_ snapshot: WatchSnapshot) -> String {
    guard let start = WatchDates.parseDay(snapshot.periodStart), let end = WatchDates.parseDay(snapshot.periodEnd) else {
      return ""
    }
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: snapshot.locale)
    formatter.setLocalizedDateFormatFromTemplate("MMMd")
    return "\(formatter.string(from: start)) – \(formatter.string(from: end))"
  }

  static func time(_ date: Date, language: String) -> String {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: language)
    formatter.setLocalizedDateFormatFromTemplate("jjmm")
    return formatter.string(from: date)
  }
}

extension Color {
  /// Цвет из снимка (RRGGBB).
  init(hex: String) {
    let value = UInt32(hex, radix: 16) ?? 0x2196F3
    self.init(
      red: Double((value >> 16) & 0xFF) / 255,
      green: Double((value >> 8) & 0xFF) / 255,
      blue: Double(value & 0xFF) / 255
    )
  }
}
