import SwiftUI
import WatchKit

enum Route: Hashable {
  /// Ввод суммы; если категория известна — трата записывается сразу.
  case amount(categoryId: String?)
  /// Выбор категории для введённой суммы.
  case category(amount: Double)
}

struct ContentView: View {
  @EnvironmentObject private var store: WatchStore
  @State private var path: [Route] = []

  var body: some View {
    NavigationStack(path: $path) {
      Group {
        if let snapshot = store.snapshot {
          HomeView(snapshot: snapshot)
        } else {
          OpenOnPhoneView()
        }
      }
      .navigationDestination(for: Route.self) { route in
        switch route {
        case .amount(let categoryId):
          AmountView(category: categoryId.flatMap { store.category($0) }, path: $path)
        case .category(let amount):
          CategoryPickView(amount: amount, path: $path)
        }
      }
    }
    .overlay {
      if let saved = store.lastSaved {
        SavedOverlay(expense: saved)
      }
    }
  }
}

// MARK: - Главный экран

struct HomeView: View {
  @EnvironmentObject private var store: WatchStore
  let snapshot: WatchSnapshot

  private func money(_ value: Double) -> String {
    WatchFormat.money(value, snapshot.currency, language: snapshot.locale)
  }

  var body: some View {
    let s = store.strings
    let left = snapshot.left
    List {
      Section {
        VStack(spacing: 2) {
          Text(WatchFormat.period(snapshot))
            .font(.footnote)
            .foregroundStyle(.secondary)
          Text(left >= 0 ? s.leftToSpend : s.overspent)
            .font(.headline)
            .foregroundStyle(left >= 0 ? Color.primary : Color.red)
          Text(money(abs(left)))
            .font(.system(size: 30, weight: .bold, design: .rounded))
            .monospacedDigit()
            .minimumScaleFactor(0.5)
            .lineLimit(1)
            .foregroundStyle(left >= 0 ? Color.accentColor : Color.red)
          ProgressView(value: min(max(snapshot.limit > 0 ? snapshot.spent / snapshot.limit : 0, 0), 1))
            .tint(left >= 0 ? Color.accentColor : Color.red)
          Text(s.spentOf(money(snapshot.spent), money(snapshot.limit)))
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .listRowBackground(Color.clear)

        NavigationLink(value: Route.amount(categoryId: nil)) {
          Label(s.addExpense, systemImage: "plus")
            .font(.headline)
        }
        .listRowBackground(Capsule().fill(Color.accentColor.opacity(0.35)))
      }

      if !snapshot.categories.isEmpty {
        Section(s.categories) {
          ForEach(snapshot.categories) { category in
            NavigationLink(value: Route.amount(categoryId: category.id)) {
              CategoryRow(category: category, money: money)
            }
          }
        }
      }

      if !snapshot.savings.isEmpty {
        Section(s.savings) {
          HStack {
            Text(s.balance)
            Spacer()
            Text(money(snapshot.balance)).foregroundStyle(Color.accentColor)
          }
          ForEach(snapshot.savings) { savings in
            VStack(alignment: .leading, spacing: 2) {
              HStack {
                Circle().fill(Color(hex: savings.color)).frame(width: 8, height: 8)
                Text(savings.name).lineLimit(1)
                Spacer()
                Text(money(savings.balance)).monospacedDigit()
              }
              if abs(savings.pending) >= 0.5 {
                Text(s.atPeriodEnd((savings.pending > 0 ? "+" : "") + money(savings.pending)))
                  .font(.footnote)
                  .foregroundStyle(savings.pending < 0 ? Color.red : Color.secondary)
              }
            }
          }
        }
      }

      Section {
        VStack(spacing: 2) {
          if !store.pending.isEmpty {
            Text(s.waitingForPhone(store.pending.count))
          }
          if let updated = snapshot.updatedDate {
            Text(s.updated(WatchFormat.time(updated, language: snapshot.locale)))
          }
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity)
        .listRowBackground(Color.clear)
      }
    }
    .navigationTitle("Budget")
  }
}

struct CategoryRow: View {
  let category: WatchCategory
  let money: (Double) -> String

  var body: some View {
    let left = category.left
    let fraction = category.limit > 0 ? category.spent / category.limit : (category.spent > 0 ? 1 : 0)
    VStack(alignment: .leading, spacing: 4) {
      HStack {
        Circle().fill(Color(hex: category.color)).frame(width: 8, height: 8)
        Text(category.name).lineLimit(1)
        Spacer(minLength: 4)
        Text(money(left))
          .monospacedDigit()
          .foregroundStyle(left < 0 ? Color.red : Color.primary)
      }
      ProgressView(value: min(max(fraction, 0), 1))
        .tint(left < 0 ? Color.red : Color(hex: category.color))
    }
  }
}

// MARK: - Ввод суммы

struct AmountView: View {
  @EnvironmentObject private var store: WatchStore
  let category: WatchCategory?
  @Binding var path: [Route]
  @State private var input = ""

  private static let maxIntegerDigits = 9

  private var amount: Double { Double(input.replacingOccurrences(of: ",", with: ".")) ?? 0 }

  private var display: String {
    let digits = input.isEmpty ? "0" : input
    guard let currency = store.snapshot?.currency else { return digits }
    return currency.prefix ? "\(currency.symbol)\(digits)" : "\(digits) \(currency.symbol)"
  }

  var body: some View {
    let s = store.strings
    let keys = [["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"], [s.decimalSeparator, "0", "⌫"]]
    VStack(spacing: 4) {
      HStack(spacing: 4) {
        Text(display)
          .font(.system(size: 24, weight: .bold, design: .rounded))
          .monospacedDigit()
          .minimumScaleFactor(0.5)
          .lineLimit(1)
          .foregroundStyle(input.isEmpty ? Color.secondary : Color.primary)
          .frame(maxWidth: .infinity, alignment: .leading)
        Button(action: next) {
          Image(systemName: category == nil ? "arrow.right" : "checkmark")
            .font(.system(size: 15, weight: .bold))
            .frame(width: 32, height: 32)
            .background(Circle().fill(amount > 0 ? Color.accentColor : Color.gray.opacity(0.3)))
        }
        .buttonStyle(.plain)
        .disabled(amount <= 0)
      }
      Grid(horizontalSpacing: 4, verticalSpacing: 4) {
        ForEach(keys, id: \.self) { row in
          GridRow {
            ForEach(row, id: \.self) { key in
              Button {
                press(key, separator: s.decimalSeparator)
              } label: {
                Group {
                  if key == "⌫" {
                    Image(systemName: "delete.left")
                  } else {
                    Text(key)
                  }
                }
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
              }
              .buttonStyle(KeyButtonStyle())
            }
          }
        }
      }
    }
    .padding(.horizontal, 2)
    .navigationTitle(category?.name ?? s.amount)
    .navigationBarTitleDisplayMode(.inline)
  }

  private func press(_ key: String, separator: String) {
    WKInterfaceDevice.current().play(.click)
    if key == "⌫" {
      if !input.isEmpty { input.removeLast() }
      return
    }
    let parts = input.split(separator: Character(separator), omittingEmptySubsequences: false)
    if key == separator {
      if parts.count == 1 { input = (input.isEmpty ? "0" : input) + key }
      return
    }
    if parts.count == 2 && parts[1].count >= 2 { return }
    if parts.count == 1 && parts[0].count >= Self.maxIntegerDigits { return }
    input = input == "0" ? key : input + key
  }

  private func next() {
    let value = amount
    guard value > 0 else { return }
    if let category {
      store.addExpense(categoryId: category.id, amount: value)
      WKInterfaceDevice.current().play(.success)
      path.removeAll()
    } else {
      path.append(.category(amount: value))
    }
  }
}

struct KeyButtonStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .background(Capsule().fill(Color.white.opacity(configuration.isPressed ? 0.32 : 0.16)))
  }
}

// MARK: - Выбор категории

struct CategoryPickView: View {
  @EnvironmentObject private var store: WatchStore
  let amount: Double
  @Binding var path: [Route]

  var body: some View {
    let s = store.strings
    let snapshot = store.snapshot
    List {
      if let snapshot {
        Text(WatchFormat.money(amount, snapshot.currency, language: snapshot.locale))
          .font(.system(size: 22, weight: .bold, design: .rounded))
          .foregroundStyle(Color.accentColor)
          .frame(maxWidth: .infinity)
          .listRowBackground(Color.clear)
        if snapshot.categories.isEmpty {
          Text(s.noCategories).font(.footnote).foregroundStyle(.secondary)
        }
        ForEach(snapshot.categories) { category in
          Button {
            store.addExpense(categoryId: category.id, amount: amount)
            WKInterfaceDevice.current().play(.success)
            path.removeAll()
          } label: {
            CategoryRow(category: category) { WatchFormat.money($0, snapshot.currency, language: snapshot.locale) }
          }
        }
      }
    }
    .navigationTitle(s.chooseCategory)
  }
}

// MARK: - Подтверждение и пустое состояние

struct SavedOverlay: View {
  @EnvironmentObject private var store: WatchStore
  let expense: WatchExpense

  var body: some View {
    let s = store.strings
    ZStack {
      Color.black.opacity(0.9).ignoresSafeArea()
      VStack(spacing: 4) {
        Image(systemName: "checkmark.circle.fill")
          .font(.system(size: 44))
          .foregroundStyle(Color.accentColor)
        Text(s.saved).font(.headline)
        if let snapshot = store.snapshot {
          Text(WatchFormat.money(expense.amount, snapshot.currency, language: snapshot.locale)
               + " · " + (store.category(expense.categoryId)?.name ?? ""))
            .font(.footnote)
            .foregroundStyle(.secondary)
            .lineLimit(1)
        }
      }
    }
    .onTapGesture { store.lastSaved = nil }
    .task {
      try? await Task.sleep(nanoseconds: 1_400_000_000)
      if store.lastSaved?.id == expense.id { store.lastSaved = nil }
    }
  }
}

struct OpenOnPhoneView: View {
  @EnvironmentObject private var store: WatchStore

  var body: some View {
    VStack(spacing: 8) {
      Image(systemName: "iphone")
        .font(.system(size: 32))
        .foregroundStyle(Color.accentColor)
      Text(store.strings.openOnPhone)
        .multilineTextAlignment(.center)
    }
    .padding()
    .navigationTitle("Budget")
  }
}
