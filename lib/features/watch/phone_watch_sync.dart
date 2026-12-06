import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/currency/app_currency.dart';
import '../../core/currency/currency_cubit.dart';
import '../../core/currency/money_format.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/locale_cubit.dart';
import '../../core/platform/home_screen_widget.dart';
import '../../core/presentation/widgets/app_notice.dart';
import '../auth/presentation/cubit/auth_cubit.dart';
import '../auth/presentation/cubit/auth_state.dart';
import '../finance_tracker/domain/entities/expense_record.dart';
import '../finance_tracker/domain/entities/finance_snapshot.dart';
import '../finance_tracker/presentation/cubit/finance_cubit.dart';
import '../finance_tracker/presentation/cubit/finance_state.dart';
import '../finance_tracker/presentation/cubit/finance_state_x.dart';
import 'phone_watch_bridge.dart';
import 'watch_snapshot.dart';

/// Держит часы и виджет на главном экране в курсе бюджета и записывает траты, сделанные на часах.
///
/// * После каждого изменения данных, валюты или языка отправляет часам и виджету
///   ([HomeScreenWidget]) свежий [WatchSnapshot].
/// * Траты с часов приходят сразу, если приложение открыто, а накопившиеся, пока
///   оно было закрыто, забираются при запуске и при возвращении в приложение.
/// * Пока пользователь не вошёл в аккаунт и не выбрал демо-режим, траты ждут:
///   часы просят открыть приложение на телефоне.
class PhoneWatchSync extends StatefulWidget {
  final Widget child;

  const PhoneWatchSync({super.key, required this.child});

  @override
  State<PhoneWatchSync> createState() => _PhoneWatchSyncState();
}

class _PhoneWatchSyncState extends State<PhoneWatchSync> with WidgetsBindingObserver {
  PhoneWatchBridge? _bridge;
  StreamSubscription<IncomingWatchExpense>? _incoming;
  Timer? _publishTimer;
  String? _publishedKey;
  bool _cleared = false;

  /// Сеанс (аккаунт или демо), для которого уже забраны накопившиеся траты.
  String? _fetchedSession;
  final _queue = <String, IncomingWatchExpense>{};
  bool _processing = false;

  @override
  void initState() {
    super.initState();
    if (!PhoneWatchBridge.isSupported) return;
    final bridge = _bridge = PhoneWatchBridge();
    _incoming = bridge.incoming.listen((e) {
      _queue[e.key] = e;
      _process();
    });
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _publishTimer?.cancel();
    _incoming?.cancel();
    _bridge?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    // Пока приложение было в фоне, мог начаться новый период и прийти траты с часов.
    _publishedKey = null;
    _fetchedSession = null;
    _sync();
  }

  /// Аккаунт или демо-режим; null — пользователь ещё на экране входа.
  String? get _session => context.read<AuthCubit>().state.maybeMap(
        authenticated: (s) => 'user:${s.user.id}',
        demoMode: (_) => 'demo',
        orElse: () => null,
      );

  bool get _signingIn => context.read<AuthCubit>().state.maybeMap(loading: (_) => true, orElse: () => false);

  FinanceSnapshot? get _data => _session == null ? null : context.read<FinanceCubit>().state.data;

  void _sync() {
    if (!mounted || _bridge == null || _signingIn) return;
    _schedulePublish();

    final session = _session;
    if (session != null && _data != null && _fetchedSession != session) {
      _fetchedSession = session;
      _fetchPending();
    }
    _process();
  }

  void _schedulePublish() {
    _publishTimer?.cancel();
    // Несколько изменений подряд (например, запись и ответ сервера) — одна отправка.
    _publishTimer = Timer(const Duration(milliseconds: 400), _publish);
  }

  Future<void> _publish() async {
    final bridge = _bridge;
    if (!mounted || bridge == null) return;

    if (_session == null) {
      if (_cleared) return;
      _cleared = true;
      _publishedKey = null;
      await Future.wait([bridge.clearSnapshot(), HomeScreenWidget.update(null)]);
      return;
    }

    final data = _data;
    if (data == null) return; // Данные ещё загружаются — часы пока показывают прежние.
    final snapshot = WatchSnapshot.fromFinance(
      data,
      currency: context.read<CurrencyCubit>().state,
      locale: context.read<LocaleCubit>().state.languageCode,
      now: DateTime.now(),
    );
    final key = snapshot.contentKey;
    if (key == _publishedKey) return;
    _publishedKey = key;
    _cleared = false;
    await Future.wait([bridge.publishSnapshot(snapshot), HomeScreenWidget.update(snapshot)]);
  }

  Future<void> _fetchPending() async {
    final pending = await _bridge?.pendingExpenses() ?? const [];
    for (final e in pending) {
      _queue[e.key] = e;
    }
    _process();
  }

  /// Записывает траты из очереди по одной. Подтверждает часам только то,
  /// что действительно попало в бюджет; остальное ждёт следующей попытки.
  Future<void> _process() async {
    if (_processing || _queue.isEmpty) return;
    _processing = true;
    try {
      while (_queue.isNotEmpty) {
        if (!mounted) return;
        final data = _data;
        if (data == null) return;
        final item = _queue.values.first;
        final expense = item.expense;

        bool recorded(FinanceSnapshot d) => d.weekEntries.any((e) => e.records.any((r) => r.id == expense.id));

        final category = data.expenseCategories.where((c) => c.id == expense.categoryId).firstOrNull;
        if (category == null) {
          // Категорию удалили, пока трата шла с часов: записать её некуда.
          debugPrint('Watch expense ${expense.id} dropped: category ${expense.categoryId} no longer exists');
        } else if (!recorded(data)) {
          final cubit = context.read<FinanceCubit>();
          await cubit.addExpenseRecord(ExpenseRecord(
            id: expense.id,
            categoryId: expense.categoryId,
            amount: expense.amount,
            date: expense.date,
            comment: expense.comment,
          ));
          final after = cubit.state.data;
          if (after == null || !recorded(after)) return; // Не сохранилось (нет сети?) — попробуем позже.
          if (mounted) _notify(expense.amount, category.name);
        }

        _queue.remove(item.key);
        await _bridge?.ackExpense(item.key);
      }
    } finally {
      _processing = false;
    }
  }

  void _notify(double amount, String categoryName) {
    final l10n = AppLocalizations.of(context);
    final currency = context.read<CurrencyCubit>().state;
    final text = formatMoney(amount, currency, Localizations.localeOf(context).languageCode);
    showAppNotice(context, l10n.expenseFromWatch(text, categoryName));
  }

  @override
  Widget build(BuildContext context) {
    if (_bridge == null) return widget.child;
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthCubit, AuthState>(listener: (_, __) => _sync()),
        BlocListener<FinanceCubit, FinanceState>(listener: (_, __) => _sync()),
        BlocListener<CurrencyCubit, AppCurrency>(listener: (_, __) => _sync()),
        BlocListener<LocaleCubit, Locale>(listener: (_, __) => _sync()),
      ],
      child: widget.child,
    );
  }
}
