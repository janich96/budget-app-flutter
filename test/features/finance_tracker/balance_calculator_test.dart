import 'package:budget_app/features/finance_tracker/domain/entities/accumulation_category.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/accumulation_operation.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/week_entry.dart';
import 'package:budget_app/features/finance_tracker/domain/services/balance_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

WeekEntry week(
  String id, {
  required Map<String, double> spent,
  required Map<String, double> limits,
  Map<String, String> links = const {},
}) {
  return WeekEntry(
    id: id,
    startDate: DateTime(2026, 1, 1),
    endDate: DateTime(2026, 1, 7),
    expenses: spent,
    limitsSnapshot: limits,
    linksSnapshot: links,
  );
}

AccumulationOperation op(String id, String accId, double amount) =>
    AccumulationOperation(id: id, accumulationId: accId, amount: amount, date: DateTime(2026, 1, 1));

void main() {
  const vacation = AccumulationCategory(id: 'vacation', name: 'Отпуск', currentBalance: 10000);
  const car = AccumulationCategory(id: 'car', name: 'Машина');

  group('accumulationBalance', () {
    test('adds savings from linked expense under its limit', () {
      final entries = [
        week('w1', spent: {'food': 4000}, limits: {'food': 5000}, links: {'food': 'vacation'}),
      ];
      expect(BalanceCalculator.accumulationBalance(vacation, entries, const []), 11000);
    });

    test('subtracts overspend of linked expense', () {
      final entries = [
        week('w1', spent: {'food': 4000}, limits: {'food': 5000}, links: {'food': 'vacation'}),
        week('w2', spent: {'food': 6500}, limits: {'food': 5000}, links: {'food': 'vacation'}),
      ];
      expect(BalanceCalculator.accumulationBalance(vacation, entries, const []), 9500);
    });

    test('can become negative', () {
      final entries = [
        week('w1', spent: {'fuel': 3000}, limits: {'fuel': 1000}, links: {'fuel': 'car'}),
      ];
      expect(BalanceCalculator.accumulationBalance(car, entries, const []), -2000);
    });

    test('ignores expenses linked to other accumulations', () {
      final entries = [
        week('w1', spent: {'fuel': 0}, limits: {'fuel': 1000}, links: {'fuel': 'car'}),
      ];
      expect(BalanceCalculator.accumulationBalance(vacation, entries, const []), 10000);
    });

    test('applies manual operations of this accumulation only', () {
      final operations = [op('1', 'vacation', 2500), op('2', 'vacation', -1000), op('3', 'car', 999)];
      expect(BalanceCalculator.accumulationBalance(vacation, const [], operations), 11500);
    });

    test('top-up restores a negative balance', () {
      final entries = [
        week('w1', spent: {'fuel': 3000}, limits: {'fuel': 1000}, links: {'fuel': 'car'}),
      ];
      expect(BalanceCalculator.accumulationBalance(car, entries, [op('1', 'car', 2000)]), 0);
    });

    test('sums cents exactly', () {
      final entries = [
        for (var i = 0; i < 10; i++)
          week('w$i', spent: {'food': 0.9}, limits: {'food': 1.0}, links: {'food': 'car'}),
      ];
      expect(BalanceCalculator.accumulationBalance(car, entries, const []), 1.0);
    });
  });

  group('unlinkedOverspend', () {
    test('counts overspend of expenses without accumulation', () {
      final entries = [
        week('w1', spent: {'fun': 3000, 'food': 6000}, limits: {'fun': 2000, 'food': 5000}, links: {'food': 'vacation'}),
      ];
      expect(BalanceCalculator.unlinkedOverspend([vacation], entries), 1000);
    });

    test('ignores savings of expenses without accumulation', () {
      final entries = [
        week('w1', spent: {'fun': 500}, limits: {'fun': 2000}),
      ];
      expect(BalanceCalculator.unlinkedOverspend([vacation], entries), 0);
    });

    test('treats expenses linked to a deleted accumulation as unlinked', () {
      final entries = [
        week('w1', spent: {'food': 6000}, limits: {'food': 5000}, links: {'food': 'deleted'}),
      ];
      expect(BalanceCalculator.unlinkedOverspend([vacation], entries), 1000);
    });
  });

  test('totalBalance = sum of accumulations minus unlinked overspend', () {
    final entries = [
      week(
        'w1',
        spent: {'food': 4000, 'fuel': 1500, 'fun': 3000},
        limits: {'food': 5000, 'fuel': 1000, 'fun': 2000},
        links: {'food': 'vacation', 'fuel': 'car'},
      ),
    ];
    final operations = [op('1', 'car', 700)];

    // vacation: 10000 + 1000 = 11000; car: 0 - 500 + 700 = 200; unlinked overspend: 1000
    expect(BalanceCalculator.totalBalance([vacation, car], entries, operations), 10200);
  });
}
