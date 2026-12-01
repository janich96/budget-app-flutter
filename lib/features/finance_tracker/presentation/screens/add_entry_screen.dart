import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/currency/money_format.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/presentation/widgets/ui.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/budget_settings.dart';
import '../../domain/entities/expense_category.dart';
import '../../domain/entities/finance_snapshot.dart';
import '../../domain/entities/week_entry.dart';
import '../../domain/services/expense_log.dart';
import '../../domain/services/week_entry_builder.dart';
import '../cubit/finance_cubit.dart';
import '../widgets/budget_dialogs.dart';
import '../widgets/finance_state_view.dart';
import '../widgets/period_format.dart';
import '../../../onboarding/tutorial/tutorial_controller.dart';
import '../../../../core/presentation/widgets/app_notice.dart';

/// Итоги трат за бюджетный период целиком — для тех, кто не записывает каждую трату.
/// Без [initialEntry] открывается текущий период; если за выбранный период уже есть
/// запись, она открывается для редактирования, чтобы не появилось двух записей за один период.
/// Отдельные траты записываются на экране [ExpenseScreen]; здесь видны их суммы по категориям.
class AddEntryScreen extends StatefulWidget {
  final WeekEntry? initialEntry;
  const AddEntryScreen({super.key, this.initialEntry});

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};

  /// Выбранный период; null — ещё не инициализирован (ждём данные).
  PeriodRange? _range;

  /// Запись, которую редактируем: переданная извне или найденная за выбранный период.
  WeekEntry? _editing;

  bool get _fixedEntry => widget.initialEntry != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialEntry;
    if (initial != null) {
      _range = PeriodRange(dateOnly(initial.startDate), dateOnly(initial.endDate));
      _editing = initial;
      _fillFrom(initial);
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(String id) =>
      _controllers.putIfAbsent(id, () => TextEditingController()..addListener(_onAmountChanged));

  /// Поля заполняются программно (в том числе во время build) — перестраивать экран не нужно.
  bool _filling = false;

  void _onAmountChanged() {
    if (!_filling && mounted) setState(() {});
  }

  void _fillFrom(WeekEntry? entry) {
    _filling = true;
    try {
      for (final c in _controllers.values) {
        c.text = '';
      }
      if (entry == null) return;
      for (final e in entry.expenses.entries) {
        _controllerFor(e.key).text = e.value == 0 ? '' : formatAmountInput(e.value);
      }
    } finally {
      _filling = false;
    }
  }

  void _selectPeriod(PeriodRange range, FinanceSnapshot data) {
    setState(() {
      _range = range;
      _editing = entryForPeriod(data.weekEntries, range);
      _fillFrom(_editing);
    });
  }

  Map<String, double> _spent(List<ExpenseCategory> categories) => {
        for (final c in categories) c.id: parseMoney(_controllerFor(c.id).text) ?? 0.0,
      };

  void _submit(FinanceSnapshot data) {
    if (!_formKey.currentState!.validate()) return;
    final range = _range!;
    final editing = _editing;
    final entry = buildWeekEntry(
      id: editing?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      startDate: editing?.startDate ?? range.start,
      endDate: editing?.endDate ?? range.end,
      categories: data.expenseCategories,
      spent: _spent(data.expenseCategories),
      budget: data.budgetSettings,
      original: editing,
      // Идущий период следует за текущими лимитами, закрытый сохраняет свои.
      refreshSnapshots: editing != null && !isPeriodClosed(editing, DateTime.now()),
    );
    context.read<FinanceCubit>().addWeekEntry(entry);
    tutorialController.emit(TutorialEvent.entrySaved);

    final l10n = AppLocalizations.of(context);
    showAppNotice(context, editing != null ? l10n.entryUpdated : l10n.entryAdded, kind: NoticeKind.success);

    if (context.canPop()) {
      context.pop();
    } else {
      // Вкладка остаётся в стеке: при следующем открытии покажем свежие данные.
      setState(() {
        _range = null;
        _editing = null;
        _fillFrom(null);
      });
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: FinanceStateView(
        builder: (context, data) {
          if (_range == null) {
            final current = data.budgetSettings.currentPeriod(DateTime.now());
            _range = current;
            _editing = entryForPeriod(data.weekEntries, current);
            _fillFrom(_editing);
          }

          final header = PageHeader(
            title: l10n.periodTotals,
            leading: context.canPop()
                ? IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back_rounded))
                : null,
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

          final spent = _spent(data.expenseCategories);
          final fields = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PeriodSwitcher(
                range: _range!,
                fixed: _fixedEntry,
                onPrevious: () => _selectPeriod(data.budgetSettings.previousPeriod(_range!), data),
                onNext: () => _selectPeriod(data.budgetSettings.nextPeriod(_range!), data),
              ),
              const SizedBox(height: 12),
              _InfoBanner(text: l10n.periodTotalsHint),
              if (_editing != null && !_fixedEntry) ...[
                const SizedBox(height: 8),
                _InfoBanner(text: l10n.editingExistingEntry),
              ],
              const SizedBox(height: 16),
              for (final (index, category) in data.expenseCategories.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _CategoryInput(
                    category: category,
                    // Для существующей записи лимит берём из её снимка.
                    limit: _editing?.limitsSnapshot[category.id] ?? category.limit,
                    controller: _controllerFor(category.id),
                    isLast: index == data.expenseCategories.length - 1,
                    onSubmitLast: () => _submit(data),
                  ),
                ),
            ],
          );

          final summary = _SummaryCard(
            data: data,
            editing: _editing,
            spent: spent,
            onSave: () => _submit(data),
          );

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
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
                              Expanded(flex: 3, child: fields),
                              const SizedBox(width: 24),
                              Expanded(flex: 2, child: summary),
                            ],
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [fields, const SizedBox(height: 8), summary],
                        );
                      },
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

class _PeriodSwitcher extends StatelessWidget {
  final PeriodRange range;
  final bool fixed;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const _PeriodSwitcher({required this.range, required this.fixed, required this.onPrevious, required this.onNext});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isCurrent = range.contains(DateTime.now());

    Widget arrow(IconData icon, String tooltip, VoidCallback onTap) => IconButton(
          tooltip: tooltip,
          onPressed: onTap,
          style: IconButton.styleFrom(backgroundColor: HeroCard.foreground(context).withValues(alpha: 0.16)),
          icon: Icon(icon, color: HeroCard.foreground(context)),
        );

    return HeroCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: Row(
        children: [
          if (!fixed) arrow(Icons.chevron_left_rounded, l10n.previousPeriod, onPrevious) else const SizedBox(width: 12),
          Expanded(
            child: Column(
              children: [
                Text(
                  isCurrent ? l10n.currentPeriod : l10n.periodExpenses,
                  style:
                      theme.textTheme.bodySmall?.copyWith(color: HeroCard.foreground(context).withValues(alpha: 0.8)),
                ),
                const SizedBox(height: 2),
                Text(
                  formatRange(context, range),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(color: HeroCard.foreground(context)),
                ),
              ],
            ),
          ),
          if (!fixed) arrow(Icons.chevron_right_rounded, l10n.nextPeriod, onNext) else const SizedBox(width: 12),
        ],
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  final String text;
  const _InfoBanner({required this.text});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Icon(Icons.edit_note_rounded, color: primary, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: primary))),
        ],
      ),
    );
  }
}

class _CategoryInput extends StatelessWidget {
  final ExpenseCategory category;
  final double limit;
  final TextEditingController controller;
  final bool isLast;
  final VoidCallback onSubmitLast;

  const _CategoryInput({
    required this.category,
    required this.limit,
    required this.controller,
    required this.isLast,
    required this.onSubmitLast,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final color = Color(category.colorValue);
    final spent = parseMoney(controller.text) ?? 0.0;
    final left = roundMoney(limit - spent);

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CategoryAvatar(color: color, icon: Icons.shopping_bag_rounded, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(category.name, style: theme.textTheme.titleSmall, overflow: TextOverflow.ellipsis),
                    Text(
                      limit > 0
                          ? '${left >= 0 ? l10n.leftToSpend : l10n.overspent}: ${context.money(left.abs())}'
                          : '${l10n.limit}: ${context.money(0)}',
                      style: theme.textTheme.bodySmall?.copyWith(color: left < 0 ? p.danger : null).tabular,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 140,
                child: TextFormField(
                  controller: controller,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.titleMedium.tabular,
                  decoration: InputDecoration(
                    hintText: '0',
                    suffixText: context.currencySymbol,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: isLast ? TextInputAction.done : TextInputAction.next,
                  onFieldSubmitted: (_) {
                    if (isLast) onSubmitLast();
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return null;
                    final amount = parseMoney(value);
                    return (amount == null || amount < 0) ? l10n.enterValidNumber : null;
                  },
                ),
              ),
            ],
          ),
          if (limit > 0) ...[
            const SizedBox(height: 12),
            ProgressBar(value: spent / limit, color: color, height: 6),
          ],
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final FinanceSnapshot data;
  final WeekEntry? editing;
  final Map<String, double> spent;
  final VoidCallback onSave;

  const _SummaryCard({required this.data, required this.editing, required this.spent, required this.onSave});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);

    var limitCents = 0;
    var spentCents = 0;
    for (final c in data.expenseCategories) {
      limitCents += toCents(editing?.limitsSnapshot[c.id] ?? c.limit);
      spentCents += toCents(spent[c.id] ?? 0);
    }
    final limit = fromCents(limitCents);
    final total = fromCents(spentCents);
    final left = roundMoney(limit - total);

    final income = editing?.incomeSnapshot ?? data.budgetSettings.income;
    final unallocated = income > 0 ? roundMoney(income - limit) : 0.0;

    Widget row(String label, String value, {Color? color, bool bold = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Expanded(child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: p.muted))),
              Text(
                value,
                style: (bold ? theme.textTheme.titleMedium : theme.textTheme.bodyLarge)?.copyWith(color: color).tabular,
              ),
            ],
          ),
        );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.total, style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          if (income > 0) row(l10n.income, context.money(income)),
          row(l10n.limit, context.money(limit)),
          row(l10n.spent, context.money(total)),
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider()),
          row(
            left >= 0 ? l10n.remaining : l10n.overspent,
            context.money(left),
            color: left >= 0 ? p.success : p.danger,
            bold: true,
          ),
          if (unallocated != 0)
            row(l10n.unallocated, context.money(unallocated), color: unallocated < 0 ? p.danger : p.success),
          const SizedBox(height: 16),
          PrimaryButton(label: l10n.save, icon: Icons.check_rounded, onPressed: onSave),
        ],
      ),
    );
  }
}
