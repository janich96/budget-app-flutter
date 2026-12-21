import 'dart:convert';

import 'package:budget_app/core/currency/app_currency.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/accumulation_category.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/expense_category.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/finance_snapshot.dart';
import 'package:budget_app/features/watch/watch_snapshot.dart';
import 'package:budget_app/wear/wear_app.dart';
import 'package:budget_app/wear/wear_bridge.dart';
import 'package:budget_app/wear/wear_store.dart';
import 'package:budget_app/wear/widgets/wear_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show Scrollable, ScrollableState;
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

  testWidgets('the tile opens the expense keypad on top of the home screen', (tester) async {
    tester.view.physicalSize = const Size(454, 454);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    // Так MainActivity передаёт маршрут из плитки (BudgetTileService.kt).
    tester.binding.platformDispatcher.defaultRouteNameTestValue = expenseRoute;
    addTearDown(tester.binding.platformDispatcher.clearDefaultRouteNameTestValue);

    final store = WearStore(WearBridge());
    await store.refresh();
    await tester.pumpWidget(WearApp(store: store, isRound: true));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Готово'), findsOneWidget);
    expect(find.text('Осталось'), findsNothing);

    await tester.fling(find.byTooltip('Готово'), const Offset(120, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Осталось'), findsOneWidget);
  });

  group('crown and swipe back', () {
    const rotary = MethodChannel('budget/rotary');
    late List<String> haptics;

    setUp(() {
      haptics = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform,
          (call) async {
        if (call.method == 'HapticFeedback.vibrate') haptics.add(call.arguments as String);
        return null;
      });
      // Вибрацию прокрутки делает MainActivity (wear) системными эффектами коронки.
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(rotary, (call) async {
        haptics.add('rotary.${call.method}');
        return true;
      });
      RotaryInput.initialize();
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        ..setMockMethodCallHandler(SystemChannels.platform, null)
        ..setMockMethodCallHandler(rotary, null);
    });

    Future<WearStore> pumpWatch(WidgetTester tester) async {
      tester.view.physicalSize = const Size(454, 454);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final store = WearStore(WearBridge());
      await store.refresh();
      await tester.pumpWidget(WearApp(store: store, isRound: true));
      await tester.pumpAndSettle();
      return store;
    }

    Future<void> rotate(WidgetTester tester, double delta) async {
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'budget/rotary',
        const StandardMethodCodec().encodeMethodCall(MethodCall('scroll', delta)),
        (_) {},
      );
      await tester.pumpAndSettle();
    }

    double homeOffset(WidgetTester tester) =>
        tester.state<ScrollableState>(find.byType(Scrollable, skipOffstage: false).first).position.pixels;

    testWidgets('the crown scrolls the list with clicks and a single bump at the edge', (tester) async {
      await pumpWatch(tester);

      await rotate(tester, -40);
      await rotate(tester, -40);
      expect(homeOffset(tester), 0);
      expect(haptics, ['rotary.limit'], reason: 'упор у края — один раз');

      haptics.clear();
      await rotate(tester, 30);
      expect(homeOffset(tester), 30);
      expect(haptics, ['rotary.tick']);

      haptics.clear();
      await rotate(tester, -10);
      expect(homeOffset(tester), 20);
      expect(haptics, isEmpty, reason: 'щелчок — не чаще, чем через 24 dp');
    });

    testWidgets('without the native crown haptics the clicks fall back to Flutter ones', (tester) async {
      // Эффект не сработал на часах (performHapticFeedback вернул false).
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(rotary, (_) async => false);
      await pumpWatch(tester);

      await rotate(tester, -40);
      expect(haptics, ['HapticFeedbackType.heavyImpact']);

      haptics.clear();
      await rotate(tester, 30);
      expect(haptics, ['HapticFeedbackType.selectionClick']);
    });

    testWidgets('the list follows the crown while it turns, not after it stops', (tester) async {
      await pumpWatch(tester);

      // Коронка шлёт сдвиги каждый кадр (и чаще): список должен ехать в каждом кадре.
      var previous = homeOffset(tester);
      for (var i = 0; i < 5; i++) {
        for (var j = 0; j < 2; j++) {
          await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
            'budget/rotary',
            const StandardMethodCodec().encodeMethodCall(MethodCall('scroll', 3.0)),
            (_) {},
          );
        }
        await tester.pump(const Duration(milliseconds: 16));
        expect(homeOffset(tester), greaterThan(previous), reason: 'кадр $i');
        previous = homeOffset(tester);
      }

      await tester.pumpAndSettle();
      expect(homeOffset(tester), 30);
    });

    testWidgets('the crown does not scroll the screen hidden under the keypad', (tester) async {
      await pumpWatch(tester);
      await tester.tap(find.text('Расход'));
      await tester.pumpAndSettle();

      await rotate(tester, 60);
      expect(homeOffset(tester), 0);
    });

    testWidgets('swiping right reveals the previous screen and goes back', (tester) async {
      await pumpWatch(tester);
      await tester.tap(find.text('Расход'));
      await tester.pumpAndSettle();
      expect(find.text('Осталось'), findsNothing);

      // Палец ещё ведёт — под экраном ввода уже виден главный.
      final gesture = await tester.startGesture(const Offset(40, 113));
      await gesture.moveBy(const Offset(20, 0));
      await gesture.moveBy(const Offset(30, 0));
      await tester.pump();
      expect(find.text('Осталось'), findsOneWidget);
      expect(find.text('250 ₽'), findsNothing);
      expect(find.byTooltip('Готово'), findsOneWidget);

      // Отпустил рано — экран вернулся на место.
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('Осталось'), findsNothing);
      expect(find.byTooltip('Готово'), findsOneWidget);

      await tester.fling(find.byTooltip('Готово'), const Offset(120, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('Осталось'), findsOneWidget);
      expect(find.byTooltip('Готово'), findsNothing);
    });
  });
}
