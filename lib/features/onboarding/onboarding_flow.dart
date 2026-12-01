import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/presentation/cubit/auth_cubit.dart';
import '../finance_tracker/domain/entities/finance_snapshot.dart';
import 'onboarding_store.dart';
import 'tutorial/tutorial_controller.dart';
import 'welcome_tour.dart';

/// Показывает вводный тур и, если пользователь согласился, запускает
/// интерактивное обучение со сводки.
Future<void> runWelcomeTour(BuildContext context) async {
  final auth = context.read<AuthCubit>().state;
  final scope = onboardingScope(auth);
  final store = OnboardingStore.instance();
  final router = GoRouter.of(context);

  final choice = await showWelcomeTour(context, demo: isDemo(auth));
  await store.set(scope, OnboardingStore.welcomeSeen, true);

  if (choice == WelcomeChoice.tutorial) {
    router.go('/dashboard');
    tutorialController.onFinished = () => store.set(scope, OnboardingStore.tutorialDone, true);
    tutorialController.start();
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
    if (!mounted || tutorialController.active) return;
    final store = OnboardingStore.instance();
    if (store.get(scope, OnboardingStore.welcomeSeen)) return;

    final data = widget.data;
    final isEmpty =
        data.expenseCategories.isEmpty && data.accumulationCategories.isEmpty && data.weekEntries.isEmpty;
    if (!isEmpty) {
      // Бюджет уже настроен (например, на другом устройстве) — тур не нужен.
      await store.set(scope, OnboardingStore.welcomeSeen, true);
      return;
    }
    await runWelcomeTour(context);
  }
}
