import 'package:budget_app/features/finance_tracker/domain/entities/expense_category.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/week_entry.dart';
import 'package:budget_app/features/finance_tracker/domain/services/week_entry_builder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime(2026, 1, 5);
  final end = DateTime(2026, 1, 11);

  test('new entry takes limits and links from current categories', () {
    final entry = buildWeekEntry(
      id: 'w1',
      startDate: start,
      endDate: end,
      categories: const [
        ExpenseCategory(id: 'food', name: 'Еда', limit: 5000, linkedAccumulationId: 'vacation'),
        ExpenseCategory(id: 'fun', name: 'Досуг', limit: 2000),
      ],
      spent: {'food': 4000},
    );

    expect(entry.expenses, {'food': 4000, 'fun': 0});
    expect(entry.limitsSnapshot, {'food': 5000, 'fun': 2000});
    expect(entry.linksSnapshot, {'food': 'vacation'});
  });

  test('editing keeps original limits and links even if categories changed', () {
    final original = WeekEntry(
      id: 'w1',
      startDate: start,
      endDate: end,
      expenses: const {'food': 4000},
      limitsSnapshot: const {'food': 5000},
      linksSnapshot: const {'food': 'vacation'},
    );

    final edited = buildWeekEntry(
      id: 'w1',
      startDate: start,
      endDate: end,
      // После записи лимит подняли, а категорию отвязали от копилки
      categories: const [ExpenseCategory(id: 'food', name: 'Еда', limit: 8000)],
      spent: {'food': 4500},
      original: original,
    );

    expect(edited.expenses, {'food': 4500});
    expect(edited.limitsSnapshot, {'food': 5000});
    expect(edited.linksSnapshot, {'food': 'vacation'});
  });

  test('editing keeps an original "no link" instead of the current link', () {
    final original = WeekEntry(
      id: 'w1',
      startDate: start,
      endDate: end,
      expenses: const {'fun': 100},
      limitsSnapshot: const {'fun': 2000},
    );

    final edited = buildWeekEntry(
      id: 'w1',
      startDate: start,
      endDate: end,
      categories: const [ExpenseCategory(id: 'fun', name: 'Досуг', limit: 2000, linkedAccumulationId: 'car')],
      spent: {'fun': 200},
      original: original,
    );

    expect(edited.linksSnapshot, isEmpty);
  });

  test('editing uses current settings for categories added after the entry', () {
    final original = WeekEntry(
      id: 'w1',
      startDate: start,
      endDate: end,
      expenses: const {'food': 4000},
      limitsSnapshot: const {'food': 5000},
    );

    final edited = buildWeekEntry(
      id: 'w1',
      startDate: start,
      endDate: end,
      categories: const [
        ExpenseCategory(id: 'food', name: 'Еда', limit: 5000),
        ExpenseCategory(id: 'taxi', name: 'Такси', limit: 1000, linkedAccumulationId: 'car'),
      ],
      spent: {'food': 4000, 'taxi': 300},
      original: original,
    );

    expect(edited.limitsSnapshot['taxi'], 1000);
    expect(edited.linksSnapshot['taxi'], 'car');
  });

  test('editing keeps data of categories deleted since', () {
    final original = WeekEntry(
      id: 'w1',
      startDate: start,
      endDate: end,
      expenses: const {'food': 4000, 'old': 700},
      limitsSnapshot: const {'food': 5000, 'old': 1000},
      linksSnapshot: const {'old': 'vacation'},
    );

    final edited = buildWeekEntry(
      id: 'w1',
      startDate: start,
      endDate: end,
      categories: const [ExpenseCategory(id: 'food', name: 'Еда', limit: 5000)],
      spent: {'food': 4100},
      original: original,
    );

    expect(edited.expenses, {'food': 4100, 'old': 700});
    expect(edited.limitsSnapshot, {'food': 5000, 'old': 1000});
    expect(edited.linksSnapshot, {'old': 'vacation'});
  });
}
