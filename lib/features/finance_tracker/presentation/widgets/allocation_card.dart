import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/currency/money_format.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/presentation/widgets/ui.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/finance_snapshot.dart';
import '../../domain/services/balance_calculator.dart';
import 'budget_dialogs.dart';

/// Распределение дохода за период по лимитам категорий:
/// цветная полоса из лимитов, свободный остаток и предупреждение,
/// если лимиты больше дохода. Ничего не запрещает — только подсказывает.
class AllocationCard extends StatelessWidget {
  final FinanceSnapshot data;

  const AllocationCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final settings = data.budgetSettings;

    if (!settings.hasIncome) {
      return AppCard(
        child: Row(
          children: [
            CategoryAvatar(color: theme.colorScheme.primary, icon: Icons.payments_rounded),
            const SizedBox(width: 16),
            Expanded(child: Text(l10n.setIncomePrompt, style: theme.textTheme.bodyMedium)),
            const SizedBox(width: 12),
            TextButton(onPressed: () => editIncome(context), child: Text(l10n.setIncome)),
          ],
        ),
      );
    }

    final income = settings.income;
    final allocated = BalanceCalculator.allocatedLimits(data.expenseCategories);
    final free = income - allocated;
    final scale = math.max(income, allocated);
    final remainderAcc = data.accumulationCategories.where((a) => a.id == settings.remainderAccumulationId).firstOrNull;

    final categories = data.expenseCategories.where((c) => c.limit > 0).toList()
      ..sort((a, b) => b.limit.compareTo(a.limit));

    final String message;
    final Color messageColor;
    if (free < 0) {
      message = l10n.overAllocatedBy(context.money(-free));
      messageColor = p.warning;
    } else if (free > 0) {
      message = remainderAcc != null
          ? l10n.unallocatedGoesTo(context.money(free), remainderAcc.name)
          : l10n.unallocatedNoTarget(context.money(free));
      messageColor = p.muted;
    } else {
      message = '';
      messageColor = p.muted;
    }

    return AppCard(
      onTap: () => editIncome(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(l10n.incomeAllocation, style: theme.textTheme.titleMedium)),
              Text(context.money(income), style: theme.textTheme.titleMedium.tabular),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 14,
              child: Row(
                children: [
                  for (final c in categories)
                    Expanded(
                      flex: math.max(1, (c.limit / scale * 1000).round()),
                      child: Container(
                        margin: const EdgeInsets.only(right: 2),
                        color: Color(c.colorValue),
                      ),
                    ),
                  if (free > 0)
                    Expanded(
                      flex: math.max(1, (free / scale * 1000).round()),
                      child: Container(color: p.success.withValues(alpha: 0.25)),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _Stat(label: l10n.allocated, value: context.money(allocated)),
              const SizedBox(width: 24),
              _Stat(
                label: l10n.unallocated,
                value: context.money(free),
                color: free < 0 ? p.danger : (free > 0 ? p.success : null),
              ),
            ],
          ),
          if (message.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(free < 0 ? Icons.warning_amber_rounded : Icons.info_outline_rounded,
                    size: 18, color: messageColor),
                const SizedBox(width: 8),
                Expanded(child: Text(message, style: theme.textTheme.bodySmall?.copyWith(color: messageColor))),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _Stat({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.bodySmall),
        const SizedBox(height: 2),
        Text(value, style: theme.textTheme.titleSmall?.copyWith(color: color).tabular),
      ],
    );
  }
}
