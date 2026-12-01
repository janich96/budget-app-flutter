import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/currency/money_format.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/presentation/widgets/ui.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/motion.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/accumulation_category.dart';
import '../../domain/entities/budget_settings.dart';
import '../../domain/entities/expense_category.dart';
import '../../domain/entities/finance_snapshot.dart';
import '../../domain/entities/week_entry.dart';
import '../../domain/services/balance_calculator.dart';
import '../../domain/services/week_entry_builder.dart';
import '../cubit/finance_cubit.dart';
import '../cubit/finance_state_x.dart';
import '../../../onboarding/onboarding_flow.dart';
import '../widgets/allocation_card.dart';
import '../widgets/finance_state_view.dart';
import '../widgets/period_format.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: FinanceStateView(
        builder: (context, data) {
          final settings = data.budgetSettings;
          final current = settings.currentPeriod(DateTime.now());
          final currentEntry = entryForPeriod(data.weekEntries, current);

          final hero = _BalanceHero(data: data, current: current, currentEntry: currentEntry);
          final period = _PeriodCard(data: data, entry: currentEntry, current: current);
          final savings = _SavingsSection(data: data);

          return OnboardingGate(
            data: data,
            child: ListView(
              padding: EdgeInsets.only(bottom: 32 + MediaQuery.paddingOf(context).bottom),
              children: [
                PageHeader(
                  title: l10n.dashboard,
                  subtitle: periodDescription(context, settings),
                  actions: [
                    IconButton(
                      tooltip: l10n.help,
                      onPressed: () => context.push('/help'),
                      icon: const Icon(Icons.help_outline_rounded),
                    ),
                  ],
                ),
                PageBody(
                  child: Padding(
                    padding: PageBody.padding(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LayoutBuilder(
                          builder: (context, constraints) {
                            if (constraints.maxWidth >= 960) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                      flex: 6, child: Column(children: [hero, const SizedBox(height: 20), period])),
                                  const SizedBox(width: 24),
                                  Expanded(
                                    flex: 5,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [AllocationCard(data: data), const SizedBox(height: 20), savings],
                                    ),
                                  ),
                                ],
                              );
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                hero,
                                const SizedBox(height: 20),
                                period,
                                const SizedBox(height: 20),
                                AllocationCard(data: data),
                                const SizedBox(height: 20),
                                savings,
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BalanceHero extends StatelessWidget {
  final FinanceSnapshot data;
  final PeriodRange current;
  final WeekEntry? currentEntry;

  const _BalanceHero({required this.data, required this.current, required this.currentEntry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final now = DateTime.now();
    // Баланс — по закрытым периодам: остаток идущего зачислится, когда он закончится.
    final total = BalanceCalculator.totalBalance(
      data.accumulationCategories,
      data.weekEntries,
      data.accumulationOperations,
      asOf: now,
    );
    final unlinked = BalanceCalculator.unlinkedOverspend(data.accumulationCategories, data.weekEntries, asOf: now);

    final entry = currentEntry;
    final limits =
        entry != null ? BalanceCalculator.totalLimit(entry) : BalanceCalculator.allocatedLimits(data.expenseCategories);
    final spent = entry != null ? BalanceCalculator.totalSpent(entry) : 0.0;
    final left = roundMoney(limits - spent);
    final daysLeft = daysBetween(DateTime.now(), current.end) + 1;

    final on = HeroCard.foreground(context);
    final white70 = on.withValues(alpha: 0.8);

    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(l10n.generalBalance, style: theme.textTheme.titleSmall?.copyWith(color: white70))),
              Pill(
                  text: formatRange(context, current), color: on, icon: Icons.calendar_today_rounded, onGradient: true),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              context.money(total),
              style: theme.textTheme.displayMedium?.copyWith(color: on, fontSize: 52).tabular,
            ),
          ),
          if (unlinked > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('${l10n.unlinkedOverspend}: ${context.money(-unlinked)}',
                  style: theme.textTheme.bodySmall?.copyWith(color: white70)),
            ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (data.budgetSettings.hasIncome)
                _HeroStat(label: l10n.income, value: context.money(data.budgetSettings.income)),
              _HeroStat(label: l10n.spent, value: context.money(spent)),
              _HeroStat(
                label: left >= 0 ? l10n.leftToSpend : l10n.overspent,
                value: context.money(left.abs()),
                highlighted: true,
              ),
              if (daysLeft > 0) _HeroStat(label: l10n.currentPeriod, value: l10n.daysLeft(daysLeft)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Плитка показателя на карточке баланса; [highlighted] — тональная, для главного числа.
class _HeroStat extends StatelessWidget {
  final String label;
  final String value;
  final bool highlighted;
  const _HeroStat({required this.label, required this.value, this.highlighted = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    // Главное число выделено «обратной» тональностью относительно карточки.
    final highlightBg = dark ? scheme.primary : scheme.primaryContainer;
    final highlightFg = dark ? scheme.onPrimary : scheme.onPrimaryContainer;
    final on = HeroCard.foreground(context);
    final fg = highlighted ? highlightFg : on;
    return Container(
      constraints: const BoxConstraints(minWidth: 112),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        color: highlighted ? highlightBg : on.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: theme.textTheme.bodySmall?.copyWith(color: fg.withValues(alpha: 0.8))),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(color: fg, fontFamily: AppTheme.wideFont).tabular,
          ),
        ],
      ),
    );
  }
}

/// Текущий период: сколько потрачено и осталось по категориям. Пока трат нет,
/// показываются лимиты из настроек категорий.
class _PeriodCard extends StatelessWidget {
  final FinanceSnapshot data;
  final WeekEntry? entry;
  final PeriodRange current;

  const _PeriodCard({required this.data, required this.entry, required this.current});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);

    if (data.expenseCategories.isEmpty && this.entry == null) {
      return AppCard(
        child: EmptyState(
          icon: Icons.receipt_long_rounded,
          message: l10n.noExpenseCategories,
          actionLabel: l10n.addExpenseCategory,
          onAction: () => context.go('/categories'),
        ),
      );
    }

    final entry = this.entry ??
        buildWeekEntry(
          id: '',
          startDate: current.start,
          endDate: current.end,
          categories: data.expenseCategories,
          spent: const {},
          budget: data.budgetSettings,
        );

    final limit = BalanceCalculator.totalLimit(entry);
    final spent = BalanceCalculator.totalSpent(entry);
    final left = roundMoney(limit - spent);
    final ids = {...entry.limitsSnapshot.keys, ...entry.expenses.keys}.toList();
    final rows = [
      for (final id in ids)
        (
          category: data.expenseCategories.where((c) => c.id == id).firstOrNull,
          limit: entry.limitsSnapshot[id] ?? 0.0,
          spent: entry.expenses[id] ?? 0.0,
        ),
    ]..sort((a, b) => b.spent.compareTo(a.spent));

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.currentPeriod, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(formatPeriod(context, entry.startDate, entry.endDate), style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.periodTotals,
                onPressed: () => context.push('/period', extra: this.entry),
                icon: const Icon(Icons.edit_note_rounded),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              RingProgress(
                value: limit > 0 ? spent / limit : (spent > 0 ? 2 : 0),
                colors: p.brandGradient,
                size: 112,
                stroke: 8,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      limit > 0 ? '${(spent / limit * 100).round()}%' : '—',
                      style: theme.textTheme.titleLarge.tabular,
                    ),
                    Text(l10n.spent.toLowerCase(), style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(left >= 0 ? l10n.leftToSpend : l10n.overspent, style: theme.textTheme.bodySmall),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        context.money(left.abs()),
                        style: theme.textTheme.headlineSmall?.copyWith(color: left >= 0 ? p.success : p.danger).tabular,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('${context.money(spent)} ${l10n.ofLimit} ${context.money(limit)}',
                        style: theme.textTheme.bodySmall.tabular),
                  ],
                ),
              ),
            ],
          ),
          if (rows.isNotEmpty) ...[
            const SizedBox(height: 20),
            GroupedList(
              children: [
                for (final row in rows)
                  _CategoryProgressRow(category: row.category, limit: row.limit, spent: row.spent),
              ],
            ),
            const SizedBox(height: 14),
          ],
          Text(l10n.periodSettlesOn(formatDate(context, current.end)), style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => context.go('/add_entry'),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.recordExpense),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryProgressRow extends StatelessWidget {
  final ExpenseCategory? category;
  final double limit;
  final double spent;

  const _CategoryProgressRow({required this.category, required this.limit, required this.spent});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final color = category != null ? Color(category!.colorValue) : p.muted;
    final over = spent > limit;

    return Padding(
      padding: EdgeInsets.zero,
      child: Row(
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
                      child: Text(
                        category?.name ?? l10n.removed,
                        style: theme.textTheme.titleSmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${context.money(spent)} / ${context.money(limit)}',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: over ? p.danger : null, fontWeight: over ? FontWeight.w700 : null)
                          .tabular,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ProgressBar(value: limit > 0 ? spent / limit : (spent > 0 ? 2 : 0), color: color, height: 6),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SavingsSection extends StatelessWidget {
  final FinanceSnapshot data;
  const _SavingsSection({required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: l10n.mySavings,
          trailing: TextButton.icon(
            onPressed: () => context.go('/categories'),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(l10n.addAccumulation),
          ),
        ),
        if (data.accumulationCategories.isEmpty)
          AppCard(child: EmptyState(icon: Icons.savings_rounded, message: l10n.noAccumulationCategories))
        else
          ResponsiveGrid(
            minItemWidth: 280,
            children: [
              for (final acc in data.accumulationCategories)
                _SavingsCard(
                  acc: acc,
                  balance: BalanceCalculator.accumulationBalance(
                    acc,
                    data.weekEntries,
                    data.accumulationOperations,
                    asOf: now,
                  ),
                  pending: BalanceCalculator.pendingContribution(acc, data.weekEntries, now),
                ),
            ],
          ),
      ],
    );
  }
}

class _SavingsCard extends StatelessWidget {
  final AccumulationCategory acc;
  final double balance;

  /// Сколько поступит (или спишется), когда закончится идущий период.
  final double pending;

  const _SavingsCard({required this.acc, required this.balance, required this.pending});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final color = Color(acc.colorValue);
    final hasTarget = acc.targetAmount > 0;
    final progress = hasTarget ? balance / acc.targetAmount : 0.0;

    final dark = theme.brightness == Brightness.dark;
    final tone = Color.alphaBlend(color.withValues(alpha: dark ? 0.22 : 0.16), theme.colorScheme.surface);
    return AppCard(
      color: tone,
      padding: const EdgeInsets.fromLTRB(20, 18, 12, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: ShapeDecoration(color: color, shape: ScallopBorder.flower),
                child: Icon(Icons.savings_rounded, color: _onColor(color), size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(acc.name, style: theme.textTheme.titleMedium, overflow: TextOverflow.ellipsis)),
            ],
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                context.money(balance),
                style: theme.textTheme.headlineMedium?.copyWith(color: balance < 0 ? p.danger : null).tabular,
              ),
            ),
          ),
          if (pending != 0)
            Padding(
              padding: const EdgeInsets.only(top: 2, right: 8),
              child: Text(
                '${l10n.expectedAtPeriodEnd}: ${pending > 0 ? '+' : ''}${context.money(pending)}',
                style: theme.textTheme.bodySmall?.copyWith(color: pending > 0 ? p.success : p.danger).tabular,
              ),
            ),
          if (hasTarget) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ProgressBar(value: progress.clamp(0.0, 1.0), color: color),
            ),
            const SizedBox(height: 6),
            Text(
              '${(progress * 100).clamp(0, 999).toStringAsFixed(0)}% · ${l10n.targetAmount.toLowerCase()} ${context.money(acc.targetAmount)}',
              style: theme.textTheme.bodySmall.tabular,
            ),
          ],
          const SizedBox(height: 14),
          // Группа соединённых кнопок Material 3 Expressive.
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Row(
              children: [
                Expanded(
                  child: _GroupButton(
                    position: _GroupPosition.first,
                    filled: true,
                    color: color,
                    icon: Icons.add_rounded,
                    label: l10n.topUp,
                    onPressed: () => _showAmountDialog(context, acc, isTopUp: true),
                  ),
                ),
                const SizedBox(width: 3),
                Expanded(
                  child: _GroupButton(
                    position: _GroupPosition.middle,
                    color: color,
                    icon: Icons.remove_rounded,
                    label: l10n.subtract,
                    onPressed: () => _showAmountDialog(context, acc, isTopUp: false),
                  ),
                ),
                const SizedBox(width: 3),
                _GroupButton(
                  position: _GroupPosition.last,
                  color: color,
                  icon: Icons.history_rounded,
                  tooltip: l10n.operationsHistory,
                  onPressed: () => _showOperationsSheet(context, acc),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Цвет текста и иконок поверх цвета категории или копилки.
Color _onColor(Color color) =>
    ThemeData.estimateBrightnessForColor(color) == Brightness.dark ? Colors.white : const Color(0xFF1C1B20);

enum _GroupPosition { first, middle, last }

/// Кнопка из группы соединённых кнопок: внешние углы скруглены сильнее внутренних.
class _GroupButton extends StatelessWidget {
  final _GroupPosition position;
  final Color color;
  final IconData icon;
  final String? label;
  final String? tooltip;
  final bool filled;
  final VoidCallback onPressed;

  const _GroupButton({
    required this.position,
    required this.color,
    required this.icon,
    required this.onPressed,
    this.label,
    this.tooltip,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const outer = Radius.circular(22);
    const inner = Radius.circular(6);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.horizontal(
        left: position == _GroupPosition.first ? outer : inner,
        right: position == _GroupPosition.last ? outer : inner,
      ),
    );
    final bg = filled ? color : color.withValues(alpha: theme.brightness == Brightness.dark ? 0.30 : 0.22);
    final fg = filled ? _onColor(color) : theme.colorScheme.onSurface;
    final content = SizedBox(
      height: 44,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: fg),
            if (label != null) ...[
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label!,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(color: fg),
                ),
              ),
            ],
          ],
        ),
      ),
    );
    final button = PressScale(
      child: Material(
        color: bg,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onPressed, child: content),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

Future<void> _showAmountDialog(BuildContext context, AccumulationCategory acc, {required bool isTopUp}) async {
  final cubit = context.read<FinanceCubit>();
  final result = await showDialog<({double amount, String comment})>(
    context: context,
    builder: (_) => _AmountDialog(acc: acc, isTopUp: isTopUp),
  );
  if (result == null) return;
  await cubit.addAccumulationOperation(acc, isTopUp ? result.amount : -result.amount, comment: result.comment);
}

void _showOperationsSheet(BuildContext context, AccumulationCategory acc) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (_) => _OperationsSheet(acc: acc),
  );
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
      title: Text('${widget.isTopUp ? l10n.topUp : l10n.deductFrom} «${widget.acc.name}»'),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration:
                  InputDecoration(labelText: l10n.amount, suffixText: context.currencySymbol, errorText: _amountError),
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
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(onPressed: _submit, child: Text(widget.isTopUp ? l10n.topUp : l10n.subtract)),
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
    final p = AppPalette.of(context);
    final dateFormat = DateFormat('d MMM y', Localizations.localeOf(context).languageCode);

    final operations = (context.watch<FinanceCubit>().state.data?.accumulationOperations ?? const [])
        .where((o) => o.accumulationId == acc.id)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text('${l10n.operationsHistory}: ${acc.name}', style: theme.textTheme.titleLarge),
          ),
          if (operations.isEmpty)
            Padding(
                padding: const EdgeInsets.all(24), child: Text(l10n.noOperations, style: theme.textTheme.bodyMedium))
          else
            Flexible(
              child: ClippedList(
                  child: ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: operations.length,
                itemBuilder: (context, index) {
                  final op = operations[index];
                  final isIncome = op.amount >= 0;
                  final color = isIncome ? p.success : p.danger;
                  return ListTile(
                    leading: CategoryAvatar(
                        color: color, icon: isIncome ? Icons.south_west_rounded : Icons.north_east_rounded, size: 40),
                    title: Text(
                      '${isIncome ? '+' : ''}${context.money(op.amount, decimals: 2)}',
                      style: theme.textTheme.titleSmall?.copyWith(color: color).tabular,
                    ),
                    subtitle: Text([dateFormat.format(op.date), if (op.comment != null) op.comment!].join(' · ')),
                    trailing: IconButton(
                      tooltip: l10n.cancelOperation,
                      icon: const Icon(Icons.undo_rounded),
                      onPressed: () => context.read<FinanceCubit>().deleteAccumulationOperation(op.id),
                    ),
                  );
                },
              )),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
