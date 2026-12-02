import 'dart:convert';

import 'package:budget_app/core/currency/app_currency.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/accumulation_category.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/expense_category.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/finance_snapshot.dart';
import 'package:budget_app/features/watch/watch_snapshot.dart';
import 'package:budget_app/wear/wear_app.dart';
import 'package:budget_app/wear/wear_bridge.dart';
import 'package:budget_app/wear/wear_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _channel = MethodChannel('budget/watch');

String snapshotJson() => jsonEncode(WatchSnapshot.fromFinance(
      const FinanceSnapshot(
        expenseCategories: [
          ExpenseCategory(id: 'food', name: 'Продукты и бытовая химия', limit: 25000),
          ExpenseCategory(id: 'fun', name: 'Развлечения', limit: 10000),
        ],
        accumulationCategories: [AccumulationCategory(id: 'v', name: 'Отпуск', currentBalance: 120000)],
        weekEntries: [],
      ),
      currency: AppCurrency.rub,
      locale: 'ru',
      now: DateTime(2026, 12, 2),
    ).toJson());

void main() {
  late List<MethodCall> calls;

  setUp(() {
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(_channel, (call) async {
      calls.add(call);
      return switch (call.method) {
        'getSnapshot' => snapshotJson(),
        'pendingExpenses' => <String>[],
        'connectedNodes' => 1,
        'sendExpense' => null,
        _ => null,
      };
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(_channel, null);
  });

  for (final side in [192.0, 227.0]) {
    testWidgets('home, amount and category screens fit a ${side.toInt()} dp round screen', (tester) async {
      tester.view.physicalSize = Size(side * 2, side * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      final store = WearStore(WearBridge());
      await store.refresh();
      await tester.pumpWidget(WearApp(store: store, isRound: true));
      await tester.pumpAndSettle();

      expect(find.text('Осталось'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Продукты и бытовая химия'), 60);
      await tester.scrollUntilVisible(find.text('Отпуск'), 60);
      await tester.scrollUntilVisible(find.text('Расход'), -60);
      await tester.ensureVisible(find.text('Расход'));
      await tester.pumpAndSettle();

      // Сумма → категория → запись.
      await tester.tap(find.text('Расход'));
      await tester.pumpAndSettle();
      for (final key in ['2', '5', '0']) {
        await tester.tap(find.text(key));
        await tester.pump();
      }
      expect(find.text('250 ₽'), findsOneWidget);
      await tester.tap(find.byTooltip('Готово'));
      await tester.pumpAndSettle();

      expect(find.text('Категория'), findsOneWidget);
      await tester.tap(find.text('Развлечения'));
      await tester.pumpAndSettle();

      final send = calls.singleWhere((c) => c.method == 'sendExpense');
      final expense = WatchExpense.fromJson(jsonDecode((send.arguments as Map)['json'] as String) as Map<String, dynamic>);
      expect(expense.categoryId, 'fun');
      expect(expense.amount, 250);
      expect(expense.id, startsWith(WatchProtocol.expenseIdPrefix));

      // Подтверждение закрывается само и возвращает на главный экран; трата уже учтена.
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Записано'), findsNothing);
      expect(find.text('Расход'), findsOneWidget);
      expect(store.pending.single.id, expense.id);
      expect(store.snapshot!.categories.firstWhere((c) => c.id == 'fun').spent, 250);
      await tester.scrollUntilVisible(find.text('Ждут телефона: 1'), 60);
    });
  }

  testWidgets('without data from the phone the watch asks to open the app', (tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async => call.method == 'getSnapshot' ? '' : null);
    final store = WearStore(WearBridge());
    await store.refresh();
    await tester.pumpWidget(WearApp(store: store, isRound: true));
    await tester.pumpAndSettle();
    expect(find.textContaining('Budget Tracker'), findsOneWidget);
  });
}
