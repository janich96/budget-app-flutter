import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';
import '../auth/presentation/cubit/auth_cubit.dart';
import '../finance_tracker/domain/entities/finance_snapshot.dart';
import '../finance_tracker/presentation/cubit/finance_cubit.dart';
import '../finance_tracker/presentation/cubit/finance_state_x.dart';
import 'example_data.dart';
import 'onboarding_store.dart';
import 'welcome_tour.dart';

/// Показывает тур и выполняет выбор пользователя (пример/шаблон или с нуля).
Future<void> runWelcomeTour(BuildContext context) async {
  final data = context.read<FinanceCubit>().state.data;
  final offerExample = data == null ||
      (data.expenseCategories.isEmpty && data.accumulationCategories.isEmpty && data.weekEntries.isEmpty);
  final scope = onboardingScope(context.read<AuthCubit>().state);
  final demo = isDemo(context.read<AuthCubit>().state);
  final cubit = context.read<FinanceCubit>();
  final language = AppLocalizations.of(context).language;
  final messenger = ScaffoldMessenger.of(context);
  final readyText = AppLocalizations.of(context).exampleReady;
  final store = OnboardingStore.instance();

  final choice = await showWelcomeTour(context, demo: demo, offerExample: offerExample);
  await store.set(scope, OnboardingStore.welcomeSeen, true);

  if (choice == WelcomeChoice.example) {
    await fillExampleBudget(cubit, language, withHistory: demo);
    // В примере период уже выбран, а доход указан — отмечаем эти шаги.
    if (demo) await store.set(scope, OnboardingStore.periodConfirmed, true);
    messenger.showSnackBar(SnackBar(content: Text(readyText)));
  }
}

/// Запускает вводный тур при первом входе в пустой бюджет
/// (отдельно для демо-режима и для каждого аккаунта).
class OnboardingGate extends StatefulWidget {
  final FinanceSnapshot data;
  final Widget child;

  const OnboardingGate({super.key, required this.data, required this.child});

  @override
  State<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends State<OnboardingGate> {
  String? _checkedScope;

  @override
  Widget build(BuildContext context) {
    final scope = onboardingScope(context.watch<AuthCubit>().state);
    if (_checkedScope != scope) {
      _checkedScope = scope;
      WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowTour(scope));
    }
    return widget.child;
  }

  Future<void> _maybeShowTour(String scope) async {
    if (!mounted) return;
    final store = OnboardingStore.instance();
    if (store.get(scope, OnboardingStore.welcomeSeen)) return;

    final data = widget.data;
    final isEmpty =
        data.expenseCategories.isEmpty && data.accumulationCategories.isEmpty && data.weekEntries.isEmpty;
    if (!isEmpty) {
      // Бюджет уже настроен (например, на другом устройстве) — тур не нужен.
      await store.set(scope, OnboardingStore.welcomeSeen, true);
      await store.set(scope, OnboardingStore.checklistHidden, true);
      return;
    }
    await runWelcomeTour(context);
  }
}
