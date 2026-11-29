import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/currency/money_format.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/accumulation_category.dart';
import '../../domain/entities/accumulation_operation.dart';
import '../../domain/services/balance_calculator.dart';
import '../../domain/entities/expense_category.dart';
import '../../domain/entities/week_entry.dart';
import '../cubit/finance_cubit.dart';
import '../cubit/finance_state.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dashboard, style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: BlocBuilder<FinanceCubit, FinanceState>(
        builder: (context, state) {
          return state.maybeWhen(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (m) => Center(child: Text(l10n.error(m), style: const TextStyle(color: Colors.red))),
            loaded: (expenses, accumulations, entries, operations) {
              if (accumulations.isEmpty) {
                return Center(child: Text(l10n.noAccumulationCategories, textAlign: TextAlign.center));
              }

              final unlinkedOverspend = BalanceCalculator.unlinkedOverspend(accumulations, entries);
              final totalBalance = BalanceCalculator.totalBalance(accumulations, entries, operations);

              final sortedEntries = [...entries]..sort((a, b) => b.startDate.compareTo(a.startDate));

              return ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                children: [
                  _HeaderCard(totalBalance: totalBalance, unlinkedOverspend: unlinkedOverspend),
                  const SizedBox(height: 24),
                  if (sortedEntries.isNotEmpty) ...[
                    Text(l10n.lastPeriod, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 16),
                    _WeeklyProgressCard(lastEntry: sortedEntries.first, expenses: expenses),
                    const SizedBox(height: 24),
                  ],
                  Text(l10n.mySavings, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  ...accumulations.asMap().entries.map((entry) {
                    final index = entry.key;
                    final acc = entry.value;
                    final calcBalance = BalanceCalculator.accumulationBalance(acc, entries, operations);

                    return TweenAnimationBuilder<double>(
                      duration: Duration(milliseconds: 400 + (index * 100)),
                      tween: Tween(begin: 0.0, end: 1.0),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, child) {
                        return Transform.translate(
                          offset: Offset(0, 20 * (1 - value)),
                          child: Opacity(opacity: value, child: child),
                        );
                      },
                      child: _AccumulationCard(
                        acc: acc,
                        calcBalance: calcBalance,
                        onSubtract: () => _showAmountDialog(context, acc, isTopUp: false),
                        onTopUp: () => _showAmountDialog(context, acc, isTopUp: true),
                        onShowHistory: () => _showOperationsSheet(context, acc),
                      ),
                    );
                  }),
                ],
              );
            },
            orElse: () => Center(child: Text(l10n.loading)),
          );
        },
      ),
    );
  }

  Future<void> _showAmountDialog(BuildContext context, AccumulationCategory acc, {required bool isTopUp}) async {
    final cubit = context.read<FinanceCubit>();
    final result = await showDialog<({double amount, String comment})>(
      context: context,
      builder: (_) => _AmountDialog(acc: acc, isTopUp: isTopUp),
    );
    if (result == null) return;
    await cubit.addAccumulationOperation(
      acc,
      isTopUp ? result.amount : -result.amount,
      comment: result.comment,
    );
  }

  void _showOperationsSheet(BuildContext context, AccumulationCategory acc) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _OperationsSheet(acc: acc),
    );
  }
}

class _AmountDialog extends StatefulWidget {
  final AccumulationCategory acc;
  final bool isTopUp;
  const _AmountDialog({required this.acc, required this.isTopUp});

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  final _amountCtrl = TextEditingController();
  final _commentCtrl = TextEditingController();
  String? _amountError;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = parseMoney(_amountCtrl.text);
    if (amount == null || amount <= 0) {
      setState(() => _amountError = AppLocalizations.of(context).enterPositiveAmount);
      return;
    }
    Navigator.pop(context, (amount: amount, comment: _commentCtrl.text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text('${widget.isTopUp ? l10n.topUp : l10n.deductFrom} "${widget.acc.name}"'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _amountCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l10n.amount,
              suffixText: context.currencySymbol,
              errorText: _amountError,
            ),
            autofocus: true,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _commentCtrl,
            decoration: InputDecoration(labelText: l10n.commentOptional),
            textCapitalization: TextCapitalization.sentences,
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.isTopUp ? l10n.topUp : l10n.subtract),
        ),
      ],
    );
  }
}

/// История ручных операций по копилке с возможностью отменить любую из них.
class _OperationsSheet extends StatelessWidget {
  final AccumulationCategory acc;
  const _OperationsSheet({required this.acc});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final dateFormat = DateFormat('dd.MM.yyyy');

    return BlocBuilder<FinanceCubit, FinanceState>(
      builder: (context, state) {
        final operations = state.maybeWhen(
          loaded: (_, __, ___, operations) =>
              operations.where((o) => o.accumulationId == acc.id).toList()..sort((a, b) => b.date.compareTo(a.date)),
          orElse: () => <AccumulationOperation>[],
        );

        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text('${l10n.operationsHistory}: ${acc.name}', style: theme.textTheme.titleLarge),
              ),
              if (operations.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(l10n.noOperations),
                )
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: operations.length,
                    itemBuilder: (context, index) {
                      final op = operations[index];
                      final isIncome = op.amount >= 0;
                      return ListTile(
                        leading: Icon(
                          isIncome ? Icons.add_circle_outline : Icons.remove_circle_outline,
                          color: isIncome ? Colors.green : theme.colorScheme.error,
                        ),
                        title: Text(
                          '${isIncome ? '+' : ''}${context.money(op.amount, decimals: 2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isIncome ? Colors.green : theme.colorScheme.error,
                          ),
                        ),
                        subtitle: Text([dateFormat.format(op.date), if (op.comment != null) op.comment!].join(' • ')),
                        trailing: IconButton(
                          tooltip: l10n.cancelOperation,
                          icon: const Icon(Icons.undo),
                          onPressed: () => context.read<FinanceCubit>().deleteAccumulationOperation(op.id),
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}

class _WeeklyProgressCard extends StatelessWidget {
  final WeekEntry lastEntry;
  final List<ExpenseCategory> expenses;
  const _WeeklyProgressCard({required this.lastEntry, required this.expenses});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...lastEntry.expenses.entries.map((entry) {
              final cat = expenses.firstWhere(
                (e) => e.id == entry.key,
                orElse: () => ExpenseCategory(id: '', name: l10n.removed, limit: 0, colorValue: Colors.grey.toARGB32()),
              );
              final spent = entry.value;
              final limit = lastEntry.limitsSnapshot[entry.key] ?? 0.0;
              final progress = limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;
              final color = Color(cat.colorValue);

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(cat.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                        Text('${spent.toStringAsFixed(0)} / ${context.money(limit)}', style: theme.textTheme.bodySmall),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: color.withValues(alpha: 0.18),
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                      ),
                    ),
                  ],
                ),
              );
            }),
            if (lastEntry.expenses.isEmpty) Center(child: Text(l10n.noWeeklyExpenses)),
          ],
        ),
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final double totalBalance;
  final double unlinkedOverspend;
  const _HeaderCard({required this.totalBalance, required this.unlinkedOverspend});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [theme.colorScheme.primaryContainer, theme.colorScheme.surface]
              : [theme.colorScheme.primary, theme.colorScheme.primary.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.generalBalance, style: TextStyle(color: isDark ? theme.colorScheme.onPrimaryContainer : Colors.white70, fontSize: 16)),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                context.money(totalBalance),
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: isDark ? theme.colorScheme.onPrimaryContainer : Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.account_balance_wallet_outlined,
                color: isDark ? theme.colorScheme.onPrimaryContainer : Colors.white24,
                size: 40,
              ),
            ],
          ),
          if (unlinkedOverspend > 0) ...[
            const SizedBox(height: 8),
            Text(
              '${l10n.unlinkedOverspend}: ${context.money(-unlinkedOverspend)}',
              style: TextStyle(
                color: isDark ? theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.8) : Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AccumulationCard extends StatelessWidget {
  final AccumulationCategory acc;
  final double calcBalance;
  final VoidCallback onSubtract;
  final VoidCallback onTopUp;
  final VoidCallback onShowHistory;

  const _AccumulationCard({
    required this.acc,
    required this.calcBalance,
    required this.onSubtract,
    required this.onTopUp,
    required this.onShowHistory,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = Color(acc.colorValue);
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.18), shape: BoxShape.circle),
                  child: Icon(Icons.savings_outlined, color: color),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(acc.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      Text(
                        acc.description ?? l10n.addSavings,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6)),
                      ),
                    ],
                  ),
                ),
                Text(
                  context.money(calcBalance),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: calcBalance < 0 ? theme.colorScheme.error : color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            if (acc.targetAmount > 0) ...[
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${l10n.targetAmount}: ${context.money(acc.targetAmount)}', style: theme.textTheme.bodySmall),
                  Text(
                    '${((calcBalance / acc.targetAmount) * 100).clamp(0, 100).toStringAsFixed(1)}%',
                    style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (calcBalance / acc.targetAmount).clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: color.withValues(alpha: 0.18),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
            ],
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 8),
            Row(
              children: [
                IconButton(
                  tooltip: l10n.operationsHistory,
                  onPressed: onShowHistory,
                  icon: Icon(Icons.history, color: color),
                  visualDensity: VisualDensity.compact,
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: onTopUp,
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: Text(l10n.topUp),
                  style: TextButton.styleFrom(
                    foregroundColor: color,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: onSubtract,
                  icon: const Icon(Icons.remove_circle_outline, size: 18),
                  label: Text(l10n.subtract),
                  style: TextButton.styleFrom(
                    foregroundColor: color,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
