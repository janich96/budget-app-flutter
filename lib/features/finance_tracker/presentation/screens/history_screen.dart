import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/currency/money_format.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/presentation/widgets/ui.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/accumulation_category.dart';
import '../../domain/entities/expense_category.dart';
import '../../domain/entities/finance_snapshot.dart';
import '../../domain/entities/week_entry.dart';
import '../../domain/services/balance_calculator.dart';
import '../cubit/finance_cubit.dart';
import '../widgets/finance_state_view.dart';
import '../widgets/period_format.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  static String _csvDate(DateTime d) => DateFormat('dd.MM.yyyy').format(d);

  /// Экранирует поле CSV: названия категорий могут содержать запятые и кавычки.
  static String _csvField(String value) {
    if (!value.contains(RegExp('[",\n]'))) return value;
    return '"${value.replaceAll('"', '""')}"';
  }

  static String generateCsv(AppLocalizations l10n, List<ExpenseCategory> expenses, List<WeekEntry> entries) {
    final buffer = StringBuffer();
    buffer.write('${_csvField(l10n.weekStart)},${_csvField(l10n.weekEnd)},${_csvField(l10n.income)}');
    for (final e in expenses) {
      buffer.write(',${_csvField('${e.name} (${l10n.limit.toLowerCase()})')}'
          ',${_csvField('${e.name} (${l10n.spent.toLowerCase()})')}'
          ',${_csvField('${e.name} (${l10n.remaining.toLowerCase()})')}');
    }
    buffer.writeln();
    for (final entry in entries) {
      buffer.write('${_csvDate(entry.startDate)},${_csvDate(entry.endDate)},${entry.incomeSnapshot}');
      for (final e in expenses) {
        final limit = entry.limitsSnapshot[e.id] ?? 0.0;
        final spent = entry.expenses[e.id] ?? 0.0;
        buffer.write(',$limit,$spent,${roundMoney(limit - spent)}');
      }
      buffer.writeln();
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: FinanceStateView(
        builder: (context, data) {
          final sorted = [...data.weekEntries]..sort((a, b) => b.startDate.compareTo(a.startDate));
          return ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              PageHeader(
                title: l10n.historyTitle,
                actions: [
                  if (sorted.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.ios_share_rounded),
                      tooltip: l10n.exportCsv,
                      onPressed: () => SharePlus.instance.share(ShareParams(
                        text: generateCsv(l10n, data.expenseCategories, sorted),
                        subject: 'Budget_${DateFormat('yyyy-MM').format(DateTime.now())}.csv',
                      )),
                    ),
                ],
              ),
              PageBody(
                child: Padding(
                  padding: PageBody.padding(context),
                  child: sorted.isEmpty
                      ? AppCard(
                          child: EmptyState(
                            icon: Icons.receipt_long_rounded,
                            message: l10n.noHistoryYet,
                            actionLabel: l10n.addPeriodExpenses,
                            onAction: () => context.go('/add_entry'),
                          ),
                        )
                      : ResponsiveGrid(
                          minItemWidth: 360,
                          spacing: 12,
                          children: [for (final entry in sorted) _HistoryTile(entry: entry, data: data)],
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final WeekEntry entry;
  final FinanceSnapshot data;

  const _HistoryTile({required this.entry, required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final limit = BalanceCalculator.totalLimit(entry);
    final spent = BalanceCalculator.totalSpent(entry);
    final remainder = roundMoney(limit - spent);
    final positive = remainder >= 0;

    return AppCard(
      padding: const EdgeInsets.all(18),
      onTap: () => _showDetails(context, entry, data),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(formatPeriod(context, entry.startDate, entry.endDate), style: theme.textTheme.titleSmall),
              ),
              Pill(
                text: '${positive ? '+' : '−'}${context.money(remainder.abs())}',
                color: positive ? p.success : p.danger,
                icon: positive ? Icons.trending_up_rounded : Icons.trending_down_rounded,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ProgressBar(value: limit > 0 ? spent / limit : (spent > 0 ? 2 : 0), color: theme.colorScheme.primary, height: 6),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${l10n.spent}: ${context.money(spent)} ${l10n.ofLimit} ${context.money(limit)}',
                  style: theme.textTheme.bodySmall.tabular,
                ),
              ),
              if (entry.incomeSnapshot > 0)
                Text('${l10n.income}: ${context.money(entry.incomeSnapshot)}', style: theme.textTheme.bodySmall.tabular),
            ],
          ),
        ],
      ),
    );
  }
}

void _showDetails(BuildContext context, WeekEntry entry, FinanceSnapshot data) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 680),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (sheetContext, scrollController) => _EntryDetails(
        entry: entry,
        data: data,
        scrollController: scrollController,
        onEdit: () {
          Navigator.pop(sheetContext);
          context.push('/add_entry', extra: entry);
        },
        onDelete: () {
          Navigator.pop(sheetContext);
          _confirmDelete(context, entry);
        },
      ),
    ),
  );
}

void _confirmDelete(BuildContext context, WeekEntry entry) {
  final l10n = AppLocalizations.of(context);
  final p = AppPalette.of(context);
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.deleteRecord),
      content: Text('${l10n.confirmDeleteRecord} ${formatPeriod(context, entry.startDate, entry.endDate)}?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(l10n.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: p.danger),
          onPressed: () {
            context.read<FinanceCubit>().deleteWeekEntry(entry.id);
            Navigator.pop(dialogContext);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.recordDeleted)));
          },
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
}

class _EntryDetails extends StatelessWidget {
  final WeekEntry entry;
  final FinanceSnapshot data;
  final ScrollController scrollController;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _EntryDetails({
    required this.entry,
    required this.data,
    required this.scrollController,
    required this.onEdit,
    required this.onDelete,
  });

  AccumulationCategory? _acc(String? id) => data.accumulationCategories.where((a) => a.id == id).firstOrNull;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final ids = {...entry.expenses.keys, ...entry.limitsSnapshot.keys}.toList();
    final unallocated = BalanceCalculator.unallocatedIncome(entry);
    final remainderAcc = _acc(entry.remainderLinkSnapshot);

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        Text(formatPeriod(context, entry.startDate, entry.endDate), style: theme.textTheme.titleLarge),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(onPressed: onEdit, icon: const Icon(Icons.edit_rounded), label: Text(l10n.edit)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onDelete,
                style: OutlinedButton.styleFrom(foregroundColor: p.danger),
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(l10n.delete),
              ),
            ),
          ],
        ),
        if (entry.incomeSnapshot > 0) ...[
          const SizedBox(height: 16),
          AppCard(
            color: p.cardHigh,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _line(context, l10n.income, context.money(entry.incomeSnapshot, decimals: 2)),
                _line(
                  context,
                  l10n.unallocated,
                  context.money(unallocated, decimals: 2),
                  color: unallocated < 0 ? p.danger : p.success,
                ),
                if (remainderAcc != null && unallocated != 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${unallocated > 0 ? l10n.redirectedToSavings : l10n.takenFromSavings}: ${remainderAcc.name}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 8),
        for (final id in ids) _categoryRow(context, id),
      ],
    );
  }

  Widget _line(BuildContext context, String label, String value, {Color? color}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: AppPalette.of(context).muted))),
          Text(value, style: theme.textTheme.titleSmall?.copyWith(color: color).tabular),
        ],
      ),
    );
  }

  Widget _categoryRow(BuildContext context, String id) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final category = data.expenseCategories.where((e) => e.id == id).firstOrNull;
    final color = category != null ? Color(category.colorValue) : p.muted;
    final limit = entry.limitsSnapshot[id] ?? 0.0;
    final spent = entry.expenses[id] ?? 0.0;
    final remainder = roundMoney(limit - spent);
    final linked = _acc(entry.linksSnapshot[id]);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CategoryAvatar(color: color, icon: Icons.shopping_bag_rounded, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(category?.name ?? l10n.changedCategory, style: theme.textTheme.titleSmall),
                    ),
                    Text(
                      context.money(remainder, decimals: 2),
                      style: theme.textTheme.titleSmall?.copyWith(color: remainder >= 0 ? p.success : p.danger).tabular,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ProgressBar(value: limit > 0 ? spent / limit : (spent > 0 ? 2 : 0), color: color, height: 6),
                const SizedBox(height: 6),
                Text(
                  '${l10n.spent}: ${context.money(spent, decimals: 2)} ${l10n.ofLimit} ${context.money(limit, decimals: 2)}',
                  style: theme.textTheme.bodySmall.tabular,
                ),
                if (linked != null && remainder != 0)
                  Text(
                    '${remainder > 0 ? l10n.redirectedToSavings : l10n.takenFromSavings}: ${linked.name}',
                    style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
