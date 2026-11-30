import 'package:budget_app/features/finance_tracker/domain/entities/budget_settings.dart';
import 'package:flutter_test/flutter_test.dart';

PeriodRange range(DateTime start, DateTime end) => PeriodRange(start, end);

void main() {
  group('week', () {
    test('defaults to Monday–Sunday weeks', () {
      const settings = BudgetSettings.defaults;
      // 30.11.2026 — понедельник
      expect(settings.periodContaining(DateTime(2026, 12, 3, 15, 30)),
          range(DateTime(2026, 11, 30), DateTime(2026, 12, 6)));
      expect(settings.periodContaining(DateTime(2026, 12, 6)), range(DateTime(2026, 11, 30), DateTime(2026, 12, 6)));
    });

    test('starts on the weekday of the anchor', () {
      // 4.12.2026 — пятница
      final settings = BudgetSettings(anchor: DateTime(2026, 12, 4));
      expect(settings.periodContaining(DateTime(2026, 12, 3)), range(DateTime(2026, 11, 27), DateTime(2026, 12, 3)));
      expect(settings.periodContaining(DateTime(2026, 12, 4)), range(DateTime(2026, 12, 4), DateTime(2026, 12, 10)));
    });
  });

  group('month', () {
    test('calendar month when the start day is 1', () {
      final settings = BudgetSettings(periodType: BudgetPeriodType.month, anchor: DateTime(2026, 1, 1));
      expect(settings.periodContaining(DateTime(2026, 2, 14)), range(DateTime(2026, 2, 1), DateTime(2026, 2, 28)));
      expect(settings.periodContaining(DateTime(2028, 2, 29)), range(DateTime(2028, 2, 1), DateTime(2028, 2, 29)));
    });

    test('salary day in the middle of the month, across the year boundary', () {
      final settings = BudgetSettings(periodType: BudgetPeriodType.month, anchor: DateTime(2026, 3, 10));
      expect(settings.periodContaining(DateTime(2026, 12, 9)), range(DateTime(2026, 11, 10), DateTime(2026, 12, 9)));
      expect(settings.periodContaining(DateTime(2026, 12, 10)), range(DateTime(2026, 12, 10), DateTime(2027, 1, 9)));
      expect(settings.periodContaining(DateTime(2027, 1, 5)), range(DateTime(2026, 12, 10), DateTime(2027, 1, 9)));
    });

    test('start day is capped at 28 so every month has it', () {
      final settings = BudgetSettings(periodType: BudgetPeriodType.month, anchor: DateTime(2026, 1, 31));
      expect(settings.monthStartDay, 28);
      expect(settings.periodContaining(DateTime(2026, 3, 1)), range(DateTime(2026, 2, 28), DateTime(2026, 3, 27)));
    });
  });

  group('fixed length', () {
    test('two weeks are counted from the anchor, also before it', () {
      final settings = BudgetSettings(periodType: BudgetPeriodType.twoWeeks, anchor: DateTime(2026, 12, 1));
      expect(settings.periodContaining(DateTime(2026, 12, 14)), range(DateTime(2026, 12, 1), DateTime(2026, 12, 14)));
      expect(settings.periodContaining(DateTime(2026, 12, 15)), range(DateTime(2026, 12, 15), DateTime(2026, 12, 28)));
      expect(settings.periodContaining(DateTime(2026, 11, 30)), range(DateTime(2026, 11, 17), DateTime(2026, 11, 30)));
    });

    test('custom number of days, stable across daylight saving changes', () {
      final settings =
          BudgetSettings(periodType: BudgetPeriodType.days, customDays: 10, anchor: DateTime(2026, 3, 20));
      expect(settings.periodContaining(DateTime(2026, 3, 30)), range(DateTime(2026, 3, 30), DateTime(2026, 4, 8)));
      expect(settings.periodContaining(DateTime(2026, 10, 26)).lengthInDays, 10);
    });
  });

  test('next and previous periods are adjacent', () {
    final settings = BudgetSettings(periodType: BudgetPeriodType.month, anchor: DateTime(2026, 1, 25));
    final current = settings.periodContaining(DateTime(2026, 12, 1));
    final next = settings.nextPeriod(current);
    final previous = settings.previousPeriod(current);
    expect(next.start, DateTime(current.end.year, current.end.month, current.end.day + 1));
    expect(previous.end, DateTime(current.start.year, current.start.month, current.start.day - 1));
    expect(settings.previousPeriod(next), current);
  });

  test('json round trip and tolerant parsing', () {
    final settings = BudgetSettings(
      periodType: BudgetPeriodType.days,
      anchor: DateTime(2026, 5, 7),
      customDays: 12,
      income: 85000.5,
      remainderAccumulationId: 'safety',
    );
    expect(BudgetSettings.fromJson(settings.toJson()), settings);

    final broken = BudgetSettings.fromJson({'periodType': 'decade', 'customDays': -3, 'income': 'a lot'});
    expect(broken.periodType, BudgetPeriodType.week);
    expect(broken.customDays, 10);
    expect(broken.income, 0);
  });
}
