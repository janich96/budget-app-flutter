import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/presentation/widgets/date_picker_dialog.dart';
import '../../../../core/presentation/widgets/ui.dart';

import '../../../../core/currency/money_format.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/budget_settings.dart';
import '../../domain/entities/finance_snapshot.dart';
import '../cubit/finance_cubit.dart';
import '../cubit/finance_state_x.dart';
import '../../../onboarding/tutorial/tutorial_controller.dart';
import 'period_format.dart';

FinanceSnapshot? _data(BuildContext context) => context.read<FinanceCubit>().state.data;

/// Диалог ввода дохода за период.
Future<void> editIncome(BuildContext context) async {
  final data = _data(context);
  if (data == null) return;
  final cubit = context.read<FinanceCubit>();
  final settings = data.budgetSettings;

  final result = await showDialog<double>(
    context: context,
    builder: (_) => _AmountInputDialog(
      initial: settings.income,
      title: AppLocalizations.of(context).incomePerPeriod,
      helper: AppLocalizations.of(context).incomeHint,
    ),
  );
  if (result == null) return;
  await cubit.saveBudgetSettings(settings.copyWith(income: result));
  tutorialController.emit(TutorialEvent.incomeSet);
}

/// Выбор копилки, куда уходит нераспределённый доход.
Future<void> editRemainderSavings(BuildContext context) async {
  final data = _data(context);
  if (data == null) return;
  final cubit = context.read<FinanceCubit>();
  final l10n = AppLocalizations.of(context);
  final settings = data.budgetSettings;

  const none = '';
  final selected = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.remainderSavings),
      contentPadding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
      content: SizedBox(
        width: 420,
        child: RadioGroup<String>(
          groupValue: settings.remainderAccumulationId ?? none,
          onChanged: (value) => Navigator.pop(dialogContext, value),
          child: ClippedList(
              child: ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(l10n.remainderSavingsHint, style: Theme.of(dialogContext).textTheme.bodySmall),
              ),
              RadioListTile<String>(value: none, title: Text(l10n.notSelected)),
              for (final acc in data.accumulationCategories)
                RadioListTile<String>(
                  value: acc.id,
                  title: Text(acc.name),
                  secondary: Icon(Icons.savings_rounded, color: Color(acc.colorValue)),
                ),
            ],
          )),
        ),
      ),
    ),
  );
  if (selected == null) return;
  await cubit.saveBudgetSettings(selected == none
      ? settings.copyWith(clearRemainderAccumulation: true)
      : settings.copyWith(remainderAccumulationId: selected));
  tutorialController.emit(TutorialEvent.remainderChosen);
}

/// Настройка периода бюджета. Если длина периода меняется, предлагает
/// пересчитать лимиты и доход под новый период.
Future<bool> editBudgetPeriod(BuildContext context) async {
  final confirmed = await _editBudgetPeriod(context);
  if (confirmed) tutorialController.emit(TutorialEvent.periodChosen);
  return confirmed;
}

Future<bool> _editBudgetPeriod(BuildContext context) async {
  final data = _data(context);
  if (data == null) return false;
  final cubit = context.read<FinanceCubit>();
  final l10n = AppLocalizations.of(context);
  final old = data.budgetSettings;

  final updated = await showDialog<BudgetSettings>(
    context: context,
    builder: (_) => _BudgetPeriodDialog(initial: old),
  );
  if (updated == null) return false;
  if (updated == old) return true;

  final lengthChanged = updated.averageLengthDays != old.averageLengthDays;
  final hasAmounts = old.hasIncome || data.expenseCategories.any((c) => c.limit > 0);
  if (!lengthChanged || !hasAmounts) {
    await cubit.saveBudgetSettings(updated);
    return true;
  }

  if (!context.mounted) return false;
  final rescale = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.rescaleTitle),
      content: Text(l10n.rescaleBody(periodTypeLabel(l10n, old), periodTypeLabel(l10n, updated))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(l10n.cancel)),
        TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l10n.keepAmounts)),
        FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l10n.rescale)),
      ],
    ),
  );
  if (rescale == null) return false;
  await cubit.changeBudgetPeriod(updated, rescale: rescale);
  return true;
}

class _AmountInputDialog extends StatefulWidget {
  final double initial;
  final String title;
  final String? helper;

  const _AmountInputDialog({required this.initial, required this.title, this.helper});

  @override
  State<_AmountInputDialog> createState() => _AmountInputDialogState();
}

class _AmountInputDialogState extends State<_AmountInputDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial == 0 ? '' : formatAmountInput(widget.initial),
  );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    final value = text.isEmpty ? 0.0 : parseMoney(text);
    if (value == null || value < 0) {
      setState(() => _error = AppLocalizations.of(context).enterValidNumber);
      return;
    }
    Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 380,
        child: TextField(
          controller: _controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: l10n.amount,
            suffixText: context.currencySymbol,
            helperText: widget.helper,
            helperMaxLines: 3,
            errorText: _error,
          ),
          onSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(onPressed: _submit, child: Text(l10n.save)),
      ],
    );
  }
}

/// 1500.0 → "1500", 12.5 → "12.5" — для подстановки суммы в поле ввода.
String formatAmountInput(double value) => value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toString();

class _BudgetPeriodDialog extends StatefulWidget {
  final BudgetSettings initial;
  const _BudgetPeriodDialog({required this.initial});

  @override
  State<_BudgetPeriodDialog> createState() => _BudgetPeriodDialogState();
}

class _BudgetPeriodDialogState extends State<_BudgetPeriodDialog> {
  late BudgetPeriodType _type = widget.initial.periodType;
  late int _weekday = widget.initial.anchor.weekday;
  late int _monthDay = widget.initial.monthStartDay;
  late DateTime _startDate = _defaultStartDate();
  late final TextEditingController _daysController = TextEditingController(text: widget.initial.customDays.toString());
  String? _daysError;

  DateTime _defaultStartDate() {
    final type = widget.initial.periodType;
    if (type == BudgetPeriodType.twoWeeks || type == BudgetPeriodType.days) return widget.initial.anchor;
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - (now.weekday - 1));
  }

  @override
  void dispose() {
    _daysController.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final picked = await showAppDatePicker(
      context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  void _submit() {
    final base = widget.initial;
    BudgetSettings result;
    switch (_type) {
      case BudgetPeriodType.week:
        // Любая дата с нужным днём недели: 1 января 2024 — понедельник.
        result = base.copyWith(periodType: _type, anchor: DateTime(2024, 1, _weekday));
      case BudgetPeriodType.month:
        result = base.copyWith(periodType: _type, anchor: DateTime(2024, 1, _monthDay));
      case BudgetPeriodType.twoWeeks:
        result = base.copyWith(periodType: _type, anchor: _startDate);
      case BudgetPeriodType.days:
        final days = int.tryParse(_daysController.text.trim());
        if (days == null || days < 1 || days > 366) {
          setState(() => _daysError = AppLocalizations.of(context).enterValidNumber);
          return;
        }
        result = base.copyWith(periodType: _type, anchor: _startDate, customDays: days);
    }
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final Widget details = switch (_type) {
      BudgetPeriodType.week => DropdownButtonFormField<int>(
          initialValue: _weekday,
          decoration: InputDecoration(labelText: l10n.weekStartsOn),
          items: [
            for (var d = 1; d <= 7; d++) DropdownMenuItem(value: d, child: Text(weekdayName(context, d))),
          ],
          onChanged: (v) => setState(() => _weekday = v ?? _weekday),
        ),
      BudgetPeriodType.month => DropdownButtonFormField<int>(
          initialValue: _monthDay,
          decoration: InputDecoration(labelText: l10n.monthStartsOn, helperText: l10n.monthStartHint),
          menuMaxHeight: 320,
          items: [
            for (var d = 1; d <= 28; d++) DropdownMenuItem(value: d, child: Text(l10n.dayOfMonth(d))),
          ],
          onChanged: (v) => setState(() => _monthDay = v ?? _monthDay),
        ),
      BudgetPeriodType.twoWeeks || BudgetPeriodType.days => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_type == BudgetPeriodType.days) ...[
              TextField(
                controller: _daysController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.periodLength,
                  suffixText: l10n.daysCount(int.tryParse(_daysController.text) ?? 0).split(' ').last,
                  errorText: _daysError,
                ),
                onChanged: (_) => setState(() => _daysError = null),
              ),
              const SizedBox(height: 12),
            ],
            InkWell(
              onTap: _pickStartDate,
              borderRadius: BorderRadius.circular(16),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.periodStartsFrom,
                  suffixIcon: const Icon(Icons.calendar_month_rounded),
                ),
                child: Text(formatDate(context, _startDate)),
              ),
            ),
          ],
        ),
    };

    return AlertDialog(
      title: Text(l10n.budgetPeriod),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Чипы переносятся строкой целиком — на узком экране подписи не рвутся по буквам.
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (type, label) in [
                    (BudgetPeriodType.week, l10n.periodWeek),
                    (BudgetPeriodType.twoWeeks, l10n.periodTwoWeeks),
                    (BudgetPeriodType.month, l10n.periodMonth),
                    (BudgetPeriodType.days, l10n.periodCustom),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: _type == type,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _type = type),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              details,
              const SizedBox(height: 16),
              Builder(builder: (context) {
                final preview = _previewSettings();
                if (preview == null) return const SizedBox.shrink();
                final current = preview.currentPeriod(DateTime.now());
                return Text(
                  '${l10n.currentPeriod}: ${formatRange(context, current)}',
                  style: theme.textTheme.bodySmall,
                );
              }),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(onPressed: _submit, child: Text(l10n.save)),
      ],
    );
  }

  BudgetSettings? _previewSettings() {
    final base = widget.initial;
    return switch (_type) {
      BudgetPeriodType.week => base.copyWith(periodType: _type, anchor: DateTime(2024, 1, _weekday)),
      BudgetPeriodType.month => base.copyWith(periodType: _type, anchor: DateTime(2024, 1, _monthDay)),
      BudgetPeriodType.twoWeeks => base.copyWith(periodType: _type, anchor: _startDate),
      BudgetPeriodType.days => switch (int.tryParse(_daysController.text.trim())) {
          final days? when days >= 1 && days <= 366 =>
            base.copyWith(periodType: _type, anchor: _startDate, customDays: days),
          _ => null,
        },
    };
  }
}
