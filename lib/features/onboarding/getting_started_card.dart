import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/presentation/widgets/ui.dart';
import '../../core/theme/app_theme.dart';
import '../auth/presentation/cubit/auth_cubit.dart';
import '../finance_tracker/domain/entities/budget_settings.dart';
import '../finance_tracker/domain/entities/finance_snapshot.dart';
import '../finance_tracker/presentation/screens/categories_screen.dart';
import '../finance_tracker/presentation/widgets/budget_dialogs.dart';
import '../finance_tracker/presentation/widgets/period_format.dart';
import 'onboarding_store.dart';

class _Step {
  final String title;
  final String hint;
  final bool done;
  final bool optional;
  final String actionLabel;
  final VoidCallback onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  const _Step({
    required this.title,
    required this.hint,
    required this.done,
    required this.actionLabel,
    required this.onAction,
    this.optional = false,
    this.secondaryLabel,
    this.onSecondary,
  });
}

/// Пошаговый чек-лист настройки бюджета. Шаги отмечаются сами, когда появляются
/// нужные данные; текущий шаг раскрыт и объясняет, что и зачем делать.
class GettingStartedCard extends StatefulWidget {
  final FinanceSnapshot data;
  const GettingStartedCard({super.key, required this.data});

  @override
  State<GettingStartedCard> createState() => _GettingStartedCardState();
}

class _GettingStartedCardState extends State<GettingStartedCard> {
  final _store = OnboardingStore.instance();

  Future<void> _mark(String scope, String flag) async {
    await _store.set(scope, flag, true);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final scope = onboardingScope(context.watch<AuthCubit>().state);
    if (_store.get(scope, OnboardingStore.checklistHidden)) return const SizedBox.shrink();

    final data = widget.data;
    final hasData =
        data.expenseCategories.isNotEmpty || data.accumulationCategories.isNotEmpty || data.weekEntries.isNotEmpty;
    // Бюджет уже настроен без тура (например, на другом устройстве) — подсказки не нужны.
    if (!_store.get(scope, OnboardingStore.welcomeSeen) && hasData) return const SizedBox.shrink();

    final settings = data.budgetSettings;

    final steps = [
      _Step(
        title: l10n.stepPeriodTitle,
        hint: '${l10n.stepPeriodHint}\n${l10n.budgetPeriod}: ${periodDescription(context, settings)}',
        done: settings != BudgetSettings.defaults || _store.get(scope, OnboardingStore.periodConfirmed),
        actionLabel: l10n.configure,
        onAction: () async {
          if (await editBudgetPeriod(context)) await _mark(scope, OnboardingStore.periodConfirmed);
        },
        secondaryLabel: l10n.keepAsIs,
        onSecondary: () => _mark(scope, OnboardingStore.periodConfirmed),
      ),
      _Step(
        title: l10n.stepIncomeTitle,
        hint: l10n.stepIncomeHint,
        optional: true,
        done: settings.hasIncome || _store.get(scope, OnboardingStore.incomeSkipped),
        actionLabel: l10n.setIncome,
        onAction: () => editIncome(context),
        secondaryLabel: l10n.skip,
        onSecondary: () => _mark(scope, OnboardingStore.incomeSkipped),
      ),
      _Step(
        title: l10n.stepSavingsTitle,
        hint: l10n.stepSavingsHint,
        done: data.accumulationCategories.isNotEmpty,
        actionLabel: l10n.create,
        onAction: () => editSavingsCategory(context, null),
      ),
      _Step(
        title: l10n.stepCategoriesTitle,
        hint: l10n.stepCategoriesHint,
        done: data.expenseCategories.isNotEmpty,
        actionLabel: l10n.addCategory,
        onAction: () => editExpenseCategory(context, null, data.accumulationCategories),
      ),
      _Step(
        title: l10n.stepEntryTitle,
        hint: l10n.stepEntryHint,
        done: data.weekEntries.isNotEmpty,
        actionLabel: l10n.addPeriodExpenses,
        onAction: () => context.go('/add_entry'),
      ),
    ];

    final doneCount = steps.where((s) => s.done).length;
    if (doneCount == steps.length) return const SizedBox.shrink();
    final current = steps.indexWhere((s) => !s.done);

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.rocket_launch_rounded, color: theme.colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.gettingStarted, style: theme.textTheme.titleMedium),
                      Text(l10n.stepsDone(doneCount, steps.length), style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                TextButton(onPressed: () => context.push('/help'), child: Text(l10n.help)),
                IconButton(
                  tooltip: l10n.hide,
                  onPressed: () => _mark(scope, OnboardingStore.checklistHidden),
                  icon: Icon(Icons.close_rounded, color: p.muted),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ProgressBar(value: doneCount / steps.length, color: theme.colorScheme.primary, height: 6),
            ),
            const SizedBox(height: 8),
            for (final (index, step) in steps.indexed)
              _StepRow(step: step, number: index + 1, expanded: index == current),
          ],
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final _Step step;
  final int number;
  final bool expanded;

  const _StepRow({required this.step, required this.number, required this.expanded});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);

    final marker = Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: step.done || expanded ? p.brand : null,
        border: step.done || expanded ? null : Border.all(color: p.muted.withValues(alpha: 0.5), width: 1.5),
      ),
      child: step.done
          ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
          : Text(
              '$number',
              style: theme.textTheme.labelMedium?.copyWith(color: expanded ? Colors.white : p.muted),
            ),
    );

    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            marker,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(text: step.title),
                        if (step.optional)
                          TextSpan(text: ' · ${l10n.optional}', style: theme.textTheme.bodySmall),
                      ]),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: step.done ? p.muted : null,
                        decoration: step.done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                  if (expanded) ...[
                    const SizedBox(height: 6),
                    Text(step.hint, style: theme.textTheme.bodySmall?.copyWith(height: 1.4)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        GradientButton(label: step.actionLabel, onPressed: step.onAction, expand: false),
                        if (step.secondaryLabel != null)
                          TextButton(onPressed: step.onSecondary, child: Text(step.secondaryLabel!)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
