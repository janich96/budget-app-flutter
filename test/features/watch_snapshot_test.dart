import 'dart:convert';

import 'package:budget_app/core/currency/app_currency.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/accumulation_category.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/budget_settings.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/expense_category.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/expense_record.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/finance_snapshot.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/week_entry.dart';
import 'package:budget_app/features/watch/watch_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';

const food = ExpenseCategory(
  id: 'food',
  name: 'Продукты',
  limit: 5000,
  linkedAccumulationId: 'vacation',
  colorValue: 0xFF2196F3,
);
const fun = ExpenseCategory(id: 'fun', name: 'Развлечения', limit: 2000, colorValue: 0xFFE91E63);
const vacation = AccumulationCategory(id: 'vacation', name: 'Отпуск', currentBalance: 10000, targetAmount: 50000);

/// Недели с понедельника; 2 декабря 2026 — среда, период 30 ноября – 6 декабря.
final now = DateTime(2026, 12, 2, 18);

FinanceSnapshot data({List<WeekEntry> entries = const []}) => FinanceSnapshot(
      expenseCategories: const [food, fun],
      accumulationCategories: const [vacation],
      weekEntries: entries,
    );

final currentWeek = WeekEntry(
  id: 'w1',
  startDate: DateTime(2026, 11, 30),
  endDate: DateTime(2026, 12, 6),
  expenses: const {'food': 1200},
  limitsSnapshot: const {'food': 5000, 'fun': 2000},
  linksSnapshot: const {'food': 'vacation'},
  records: [
    ExpenseRecord(id: 'watch-1', categoryId: 'food', amount: 200, date: DateTime(2026, 12, 1)),
    ExpenseRecord(id: 'r2', categoryId: 'food', amount: 1000, date: DateTime(2026, 12, 2)),
  ],
);

void main() {
  test('snapshot shows the current period the way the dashboard does', () {
    final s = WatchSnapshot.fromFinance(data(entries: [currentWeek]), currency: AppCurrency.rub, locale: 'ru', now: now);

    expect(s.periodStart, DateTime(2026, 11, 30));
    expect(s.periodEnd, DateTime(2026, 12, 6));
    expect(s.limit, 7000);
    expect(s.spent, 1200);
    expect(s.left, 5800);
    expect(s.categories.map((c) => (c.id, c.color, c.left)), [('food', '2196F3', 3800.0), ('fun', 'E91E63', 2000.0)]);
    // Идущий период ещё не закрыт: копилка ждёт остаток в конце периода.
    expect(s.savings.single.balance, 10000);
    expect(s.savings.single.pending, 3800);
    expect(s.recordIds, {'watch-1'});
    expect(s.currency.symbol, '₽');
  });

  test('without an entry for the period, limits come from the categories', () {
    final s = WatchSnapshot.fromFinance(data(), currency: AppCurrency.usd, locale: 'en', now: now);
    expect(s.limit, 7000);
    expect(s.spent, 0);
  });

  test('JSON round trip (the format Swift decodes too)', () {
    final s = WatchSnapshot.fromFinance(data(entries: [currentWeek]), currency: AppCurrency.rub, locale: 'ru', now: now);
    final back = WatchSnapshot.fromJson(jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>);
    expect(back.contentKey, s.contentKey);
    expect(s.toJson()['periodStart'], '2026-11-30');
  });

  test('pending watch expenses count until the phone records them', () {
    final s = WatchSnapshot.fromFinance(data(entries: [currentWeek]), currency: AppCurrency.rub, locale: 'ru', now: now);
    final pending = [
      WatchExpense(id: 'watch-1', categoryId: 'food', amount: 200, date: DateTime(2026, 12, 1)), // уже записана
      WatchExpense(id: 'watch-2', categoryId: 'fun', amount: 300, date: DateTime(2026, 12, 2, 12)),
      WatchExpense(id: 'watch-3', categoryId: 'fun', amount: 999, date: DateTime(2026, 12, 9)), // следующий период
    ];
    final shown = s.withPending(pending);
    expect(shown.spent, 1500);
    expect(shown.categories.firstWhere((c) => c.id == 'fun').spent, 300);
    expect(shown.categories.firstWhere((c) => c.id == 'food').spent, 1200);
  });

  test('watch expense dates travel in UTC and come back as local time', () {
    final local = DateTime(2026, 12, 2, 23, 30);
    final e = WatchExpense(id: 'watch-1', categoryId: 'food', amount: 1, date: local);
    final back = WatchExpense.fromJson(jsonDecode(jsonEncode(e.toJson())) as Map<String, dynamic>);
    expect(back.date, local);
    expect(back.date.isUtc, isFalse);
  });

  test('settings change the period on the watch too', () {
    final monthly = data().copyWith(
      budgetSettings: BudgetSettings(periodType: BudgetPeriodType.month, anchor: DateTime(2026, 1, 10)),
    );
    final s = WatchSnapshot.fromFinance(monthly, currency: AppCurrency.eur, locale: 'en', now: now);
    expect(s.periodStart, DateTime(2026, 11, 10));
    expect(s.periodEnd, DateTime(2026, 12, 9));
  });
}
