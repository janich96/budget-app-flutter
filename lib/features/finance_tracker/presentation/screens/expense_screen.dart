import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/currency/money_format.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/presentation/widgets/date_picker_dialog.dart';
import '../../../../core/presentation/widgets/ui.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/motion.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/budget_settings.dart';
import '../../domain/entities/expense_category.dart';
import '../../domain/entities/expense_record.dart';
import '../../domain/entities/finance_snapshot.dart';
import '../../domain/entities/week_entry.dart';
import '../../domain/services/balance_calculator.dart';
import '../cubit/finance_cubit.dart';
import '../widgets/finance_state_view.dart';
import '../widgets/period_format.dart';
import '../../../onboarding/tutorial/tutorial_controller.dart';

/// Запись трат по мере покупок: сумма, категория, дата и комментарий.
/// Рядом — траты периода выбранной даты и остатки лимитов по категориям.
class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  final _amount = TextEditingController();
  final _comment = TextEditingController();
  final _amountFocus = FocusNode();
  String? _categoryId;
  DateTime _date = dateOnly(DateTime.now());
  String? _amountError;

  @override
  void dispose() {
    _amount.dispose();
    _comment.dispose();
    _amountFocus.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showAppDatePicker(
      context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  /// Дата траты: сегодня — текущее время, другой день — его полдень,
  /// чтобы траты в списке шли по порядку.
  DateTime _recordDate() {
    final now = DateTime.now();
    if (_date == dateOnly(now)) return now;
    return DateTime(_date.year, _date.month, _date.day, 12);
  }

  Future<void> _submit(List<ExpenseCategory> categories) async {
    final l10n = AppLocalizations.of(context);
    final amount = parseMoney(_amount.text);
    if (amount == null || amount <= 0) {
      setState(() => _amountError = l10n.enterPositiveAmount);
      _amountFocus.requestFocus();
      return;
    }
    final category = categories.where((c) => c.id == _categoryId).firstOrNull;
    if (category == null) return;

    final cubit = context.read<FinanceCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final record = await cubit.addExpense(
      categoryId: category.id,
      amount: amount,
      date: _recordDate(),
      comment: _comment.text,
    );
    if (record == null || !mounted) return;
    tutorialController.emit(TutorialEvent.entrySaved);

    setState(() {
      _amount.clear();
      _comment.clear();
      _amountError = null;
    });
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text('${l10n.expenseRecorded}: ${category.name}, ${context.money(amount, decimals: 2)}'),
      action: SnackBarAction(label: l10n.undo, onPressed: () => cubit.deleteExpenseRecord(record.id)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: FinanceStateView(
        builder: (context, data) {
          final header = PageHeader(
            title: l10n.newExpense,
            actions: [
              IconButton(
                tooltip: l10n.periodTotals,
                onPressed: () => context.push('/period'),
                icon: const Icon(Icons.edit_note_rounded),
              ),
            ],
          );

          if (data.expenseCategories.isEmpty) {
            return ListView(children: [
              header,
              PageBody(
                child: Padding(
                  padding: PageBody.padding(context),
                  child: AppCard(
                    child: EmptyState(
                      icon: Icons.donut_large_rounded,
                      message: l10n.noExpenseCategories,
                      actionLabel: l10n.addExpenseCategory,
                      onAction: () => context.go('/categories'),
                    ),
                  ),
                ),
              ),
            ]);
          }

          if (!data.expenseCategories.any((c) => c.id == _categoryId)) {
            _categoryId = data.expenseCategories.first.id;
          }
          final range = data.budgetSettings.periodContaining(_date);
          final entry = entryForPeriod(data.weekEntries, range);

          final form = _ExpenseForm(
            data: data,
            entry: entry,
            amount: _amount,
            amountFocus: _amountFocus,
            amountError: _amountError,
            comment: _comment,
            categoryId: _categoryId!,
            date: _date,
            onCategory: (id) => setState(() => _categoryId = id),
            onPickDate: _pickDate,
            onAmountChanged: () {
              if (_amountError != null) setState(() => _amountError = null);
            },
            onSubmit: () => _submit(data.expenseCategories),
          );
          final log = _PeriodLog(data: data, range: range, entry: entry);

          return ListView(
            padding: EdgeInsets.only(bottom: 32 + MediaQuery.paddingOf(context).bottom),
            children: [
              header,
              PageBody(
                child: Padding(
                  padding: PageBody.padding(context),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth >= 900) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 5, child: form),
                            const SizedBox(width: 24),
                            Expanded(flex: 4, child: log),
                          ],
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [form, const SizedBox(height: 20), log],
                      );
                    },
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

class _ExpenseForm extends StatelessWidget {
  final FinanceSnapshot data;
  final WeekEntry? entry;
  final TextEditingController amount;
  final FocusNode amountFocus;
  final String? amountError;
  final TextEditingController comment;
  final String categoryId;
  final DateTime date;
  final ValueChanged<String> onCategory;
  final VoidCallback onPickDate;
  final VoidCallback onAmountChanged;
  final VoidCallback onSubmit;

  const _ExpenseForm({
    required this.data,
    required this.entry,
    required this.amount,
    required this.amountFocus,
    required this.amountError,
    required this.comment,
    required this.categoryId,
    required this.date,
    required this.onCategory,
    required this.onPickDate,
    required this.onAmountChanged,
    required this.onSubmit,
  });

  String _dateLabel(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = dateOnly(DateTime.now());
    if (date == today) return l10n.today;
    if (date == DateTime(today.year, today.month, today.day - 1)) return l10n.yesterday;
    return DateFormat('EEE, d MMM y', Localizations.localeOf(context).languageCode).format(date);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final entry = this.entry;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TutorialTarget(
            id: TutorialTargets.entryFirstInput,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: amount,
                  focusNode: amountFocus,
                  style: theme.textTheme.headlineSmall.tabular,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: l10n.amount,
                    hintText: '0',
                    suffixText: context.currencySymbol,
                    errorText: amountError,
                  ),
                  onChanged: (_) => onAmountChanged(),
                  onSubmitted: (_) => onSubmit(),
                ),
                const SizedBox(height: 18),
                Text(l10n.category, style: theme.textTheme.titleSmall),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final category in data.expenseCategories)
                      _CategoryChoice(
                        category: category,
                        // Лимит идущего периода — из его записи, если она уже есть.
                        limit: entry?.limitsSnapshot[category.id] ?? category.limit,
                        spent: entry?.expenses[category.id] ?? 0,
                        selected: category.id == categoryId,
                        onTap: () => onCategory(category.id),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(builder: (context, constraints) {
            final dateButton = OutlinedButton.icon(
              onPressed: onPickDate,
              icon: const Icon(Icons.calendar_today_rounded, size: 18),
              label: Text(_dateLabel(context), overflow: TextOverflow.ellipsis),
            );
            final commentField = TextField(
              controller: comment,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.commentOptional),
              onSubmitted: (_) => onSubmit(),
            );
            if (constraints.maxWidth < 440) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [dateButton, const SizedBox(height: 12), commentField],
              );
            }
            return Row(
              children: [
                SizedBox(width: 190, child: dateButton),
                const SizedBox(width: 12),
                Expanded(child: commentField),
              ],
            );
          }),
          const SizedBox(height: 20),
          TutorialTarget(
            id: TutorialTargets.entrySave,
            child: PrimaryButton(label: l10n.recordExpense, icon: Icons.check_rounded, onPressed: onSubmit),
          ),
        ],
      ),
    );
  }
}

/// Выбор категории: цвет, название и сколько ещё можно потратить в периоде.
class _CategoryChoice extends StatelessWidget {
  final ExpenseCategory category;
  final double limit;
  final double spent;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChoice({
    required this.category,
    required this.limit,
    required this.spent,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final color = Color(category.colorValue);
    final left = roundMoney(limit - spent);
    // Выбранная категория скругляется сильнее — смена формы в духе Material 3 Expressive.
    final radius = BorderRadius.circular(selected ? 26 : 12);

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 120, maxWidth: 240),
      child: PressScale(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: AnimatedContainer(
              duration: AppMotion.spatial.duration,
              curve: AppMotion.spatial,
              padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
              decoration: BoxDecoration(
                color: selected ? color.withValues(alpha: 0.16) : p.cardHigh,
                borderRadius: radius,
                border: Border.all(color: selected ? color : p.border, width: selected ? 2 : 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: AppMotion.spatialFast.duration,
                    switchInCurve: AppMotion.spatialFast,
                    transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
                    child: selected
                        ? Icon(Icons.check_circle_rounded, key: const ValueKey(true), color: color, size: 18)
                        : Container(
                            key: const ValueKey(false),
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                          ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(category.name, style: theme.textTheme.titleSmall, overflow: TextOverflow.ellipsis),
                        Text(
                          limit > 0 || spent > 0 ? context.money(left) : '—',
                          style: theme.textTheme.bodySmall?.copyWith(color: left < 0 ? p.danger : null).tabular,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Траты периода: сколько осталось и список отдельных трат с возможностью удалить.
class _PeriodLog extends StatelessWidget {
  final FinanceSnapshot data;
  final PeriodRange range;
  final WeekEntry? entry;

  const _PeriodLog({required this.data, required this.range, required this.entry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final entry = this.entry;
    final now = DateTime.now();
    final isCurrent = range.contains(now);
    final closed = range.end.isBefore(dateOnly(now));

    final limit =
        entry != null ? BalanceCalculator.totalLimit(entry) : BalanceCalculator.allocatedLimits(data.expenseCategories);
    final spent = entry != null ? BalanceCalculator.totalSpent(entry) : 0.0;
    final left = roundMoney(limit - spent);

    final records = [...?entry?.records]..sort((a, b) => b.date.compareTo(a.date));
    // Итоги, введённые вручную на экране «Итоги за период», без отдельных трат.
    final unitemized = entry == null
        ? 0.0
        : roundMoney(spent - fromCents(entry.records.fold<int>(0, (sum, r) => sum + toCents(r.amount))));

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
                    Text(isCurrent ? l10n.currentPeriod : l10n.periodSpending, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(formatRange(context, range), style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              if (!closed)
                Pill(text: l10n.periodInProgress, color: theme.colorScheme.primary, icon: Icons.schedule_rounded),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(left >= 0 ? l10n.leftToSpend : l10n.overspent, style: theme.textTheme.bodySmall),
              ),
              Text(
                context.money(left.abs()),
                style: theme.textTheme.titleLarge?.copyWith(color: left >= 0 ? p.success : p.danger).tabular,
              ),
            ],
          ),
          const SizedBox(height: 8),
          ProgressBar(
              value: limit > 0 ? spent / limit : (spent > 0 ? 2 : 0), color: theme.colorScheme.primary, height: 6),
          const SizedBox(height: 6),
          Text('${context.money(spent)} ${l10n.ofLimit} ${context.money(limit)}',
              style: theme.textTheme.bodySmall.tabular),
          const SizedBox(height: 12),
          Text(
            closed ? l10n.periodClosedNote : l10n.periodSettlesOn(formatDate(context, range.end)),
            style: theme.textTheme.bodySmall,
          ),
          const Padding(padding: EdgeInsets.symmetric(vertical: 14), child: Divider()),
          if (records.isEmpty && unitemized == 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(l10n.noExpensesYet,
                  textAlign: TextAlign.center, style: theme.textTheme.bodyMedium?.copyWith(color: p.muted)),
            ),
          if (records.isNotEmpty)
            GroupedList(
              itemPadding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
              children: [for (final record in records) ExpenseRecordTile(record: record, data: data)],
            ),
          if (unitemized > 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  CategoryAvatar(color: p.muted, icon: Icons.edit_note_rounded, size: 36),
                  const SizedBox(width: 12),
                  Expanded(child: Text(l10n.unitemized, style: theme.textTheme.titleSmall)),
                  Text('−${context.money(unitemized, decimals: 2)}', style: theme.textTheme.titleSmall.tabular),
                  const SizedBox(width: 48),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Строка отдельной траты: категория, комментарий, дата, сумма и удаление с отменой.
class ExpenseRecordTile extends StatelessWidget {
  final ExpenseRecord record;
  final FinanceSnapshot data;

  const ExpenseRecordTile({super.key, required this.record, required this.data});

  Future<void> _delete(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<FinanceCubit>();
    final messenger = ScaffoldMessenger.of(context);
    await cubit.deleteExpenseRecord(record.id);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text(l10n.expenseDeleted),
      action: SnackBarAction(label: l10n.undo, onPressed: () => cubit.addExpenseRecord(record)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final category = data.expenseCategories.where((c) => c.id == record.categoryId).firstOrNull;
    final locale = Localizations.localeOf(context).languageCode;
    final date = DateFormat('EEE, d MMM', locale).format(record.date);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          CategoryAvatar(
            color: category != null ? Color(category.colorValue) : p.muted,
            icon: Icons.shopping_bag_rounded,
            size: 36,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(category?.name ?? l10n.removed,
                    style: theme.textTheme.titleSmall, overflow: TextOverflow.ellipsis),
                Text(
                  [date, if (record.comment != null) record.comment!].join(' · '),
                  style: theme.textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text('−${context.money(record.amount, decimals: 2)}', style: theme.textTheme.titleSmall.tabular),
          IconButton(
            tooltip: l10n.deleteExpense,
            onPressed: () => _delete(context),
            icon: Icon(Icons.close_rounded, size: 18, color: p.muted),
          ),
        ],
      ),
    );
  }
}
