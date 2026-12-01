import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/currency/money_format.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/presentation/widgets/ui.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/motion.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/accumulation_category.dart';
import '../../domain/entities/expense_category.dart';
import '../../domain/entities/finance_snapshot.dart';
import '../cubit/finance_cubit.dart';
import '../widgets/allocation_card.dart';
import '../widgets/budget_dialogs.dart';
import '../widgets/finance_state_view.dart';
import '../widgets/period_format.dart';
import '../../../onboarding/tutorial/tutorial_controller.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this)
    // Обучению нужно знать открытую вкладку, чтобы подсказать нужную.
    ..addListener(() => tutorialController.setCategoriesTab(_tabs.index));

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = AppPalette.of(context);

    return Scaffold(
      body: FinanceStateView(
        builder: (context, data) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeader(
              title: l10n.categories,
              subtitle: '${l10n.spendingLimit}: ${periodTypeLabel(l10n, data.budgetSettings).toLowerCase()}',
            ),
            PageBody(
              child: Padding(
                padding: PageBody.padding(context),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: p.card,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: p.border),
                      ),
                      child: TabBar(
                        controller: _tabs,
                        tabs: [
                          _TargetTab(id: TutorialTargets.tabExpenses, text: l10n.expensesTab),
                          _TargetTab(id: TutorialTargets.tabSavings, text: l10n.savingsTab),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  _ExpenseCategoriesTab(data: data),
                  _SavingsTab(data: data),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Вкладка, которую обучение может подсветить.
class _TargetTab extends StatelessWidget implements PreferredSizeWidget {
  final String id;
  final String text;

  const _TargetTab({required this.id, required this.text});

  @override
  Size get preferredSize => const Size.fromHeight(40);

  @override
  Widget build(BuildContext context) => TutorialTarget(id: id, child: Tab(text: text, height: 40));
}

class _TabScroll extends StatelessWidget {
  final List<Widget> children;
  const _TabScroll({required this.children});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.only(top: 12, bottom: 32 + MediaQuery.paddingOf(context).bottom),
      children: [
        PageBody(
          child: Padding(
            padding: PageBody.padding(context),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          ),
        ),
      ],
    );
  }
}

class _ExpenseCategoriesTab extends StatelessWidget {
  final FinanceSnapshot data;
  const _ExpenseCategoriesTab({required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _TabScroll(
      children: [
        AllocationCard(data: data),
        const SizedBox(height: 24),
        SectionHeader(
          title: l10n.expenseCategories,
          trailing: TutorialTarget(
            id: TutorialTargets.addCategory,
            child: TextButton.icon(
              onPressed: () => editExpenseCategory(context, null, data.accumulationCategories),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.addCategory),
            ),
          ),
        ),
        if (data.expenseCategories.isEmpty)
          AppCard(
            child: EmptyState(
              icon: Icons.donut_large_rounded,
              message: l10n.noExpenseCategories,
              actionLabel: l10n.addExpenseCategory,
              onAction: () => editExpenseCategory(context, null, data.accumulationCategories),
            ),
          )
        else
          ResponsiveGrid(
            minItemWidth: 320,
            spacing: 12,
            children: [
              for (final category in data.expenseCategories)
                _ExpenseCategoryTile(category: category, accumulations: data.accumulationCategories),
            ],
          ),
      ],
    );
  }
}

class _SavingsTab extends StatelessWidget {
  final FinanceSnapshot data;
  const _SavingsTab({required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _TabScroll(
      children: [
        SectionHeader(
          title: l10n.accumulationCategories,
          trailing: TutorialTarget(
            id: TutorialTargets.addSavings,
            child: TextButton.icon(
              onPressed: () => editSavingsCategory(context, null),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.addAccumulation),
            ),
          ),
        ),
        if (data.accumulationCategories.isEmpty)
          AppCard(
            child: EmptyState(
              icon: Icons.savings_rounded,
              message: l10n.noSavingsCategories,
              actionLabel: l10n.addAccumulation,
              onAction: () => editSavingsCategory(context, null),
            ),
          )
        else
          ResponsiveGrid(
            minItemWidth: 320,
            spacing: 12,
            children: [
              for (final acc in data.accumulationCategories)
                _SavingsTile(
                  category: acc,
                  isRemainderTarget: data.budgetSettings.remainderAccumulationId == acc.id,
                ),
            ],
          ),
      ],
    );
  }
}

void editExpenseCategory(BuildContext context, ExpenseCategory? existing, List<AccumulationCategory> accumulations) {
  final cubit = context.read<FinanceCubit>();
  showDialog<void>(
    context: context,
    builder: (_) => _EditExpenseCategoryDialog(
      existing: existing,
      accumulationCategories: accumulations,
      onSave: (category) {
        cubit.saveExpenseCategory(category);
        tutorialController.emit(TutorialEvent.categorySaved);
      },
      onDelete: existing != null ? () => cubit.deleteExpenseCategory(existing.id) : null,
    ),
  );
}

void editSavingsCategory(BuildContext context, AccumulationCategory? existing) {
  final cubit = context.read<FinanceCubit>();
  showDialog<void>(
    context: context,
    builder: (_) => _EditAccumulationCategoryDialog(
      existing: existing,
      onSave: (category) {
        cubit.saveAccumulationCategory(category);
        tutorialController.emit(TutorialEvent.savingsSaved);
      },
      onDelete: existing != null ? () => cubit.deleteAccumulationCategory(existing.id) : null,
    ),
  );
}

class _ExpenseCategoryTile extends StatelessWidget {
  final ExpenseCategory category;
  final List<AccumulationCategory> accumulations;
  const _ExpenseCategoryTile({required this.category, required this.accumulations});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final linked = accumulations.where((a) => a.id == category.linkedAccumulationId).firstOrNull;
    final color = Color(category.colorValue);

    return AppCard(
      padding: const EdgeInsets.all(16),
      onTap: () => editExpenseCategory(context, category, accumulations),
      child: Row(
        children: [
          CategoryAvatar(color: color, icon: Icons.shopping_bag_rounded),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(category.name, style: theme.textTheme.titleSmall, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(linked != null ? Icons.link_rounded : Icons.link_off_rounded, size: 14, color: p.muted),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(linked?.name ?? l10n.noLink,
                          style: theme.textTheme.bodySmall, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(context.money(category.limit), style: theme.textTheme.titleSmall.tabular),
        ],
      ),
    );
  }
}

class _SavingsTile extends StatelessWidget {
  final AccumulationCategory category;
  final bool isRemainderTarget;
  const _SavingsTile({required this.category, required this.isRemainderTarget});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final color = Color(category.colorValue);

    return AppCard(
      padding: const EdgeInsets.all(16),
      onTap: () => editSavingsCategory(context, category),
      child: Row(
        children: [
          CategoryAvatar(color: color, icon: Icons.savings_rounded, shape: ScallopBorder.flower),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(category.name, style: theme.textTheme.titleSmall, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(
                  '${l10n.baseBalance}: ${context.money(category.currentBalance)}',
                  style: theme.textTheme.bodySmall.tabular,
                ),
                if (isRemainderTarget) ...[
                  const SizedBox(height: 6),
                  Pill(text: l10n.remainderSavings, color: p.success, icon: Icons.south_west_rounded),
                ],
              ],
            ),
          ),
          if (category.targetAmount > 0) ...[
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(l10n.targetAmount, style: theme.textTheme.bodySmall),
                Text(context.money(category.targetAmount), style: theme.textTheme.titleSmall.tabular),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ColorPicker extends StatelessWidget {
  final int selectedColor;
  final ValueChanged<int> onColorSelected;

  const _ColorPicker({required this.selectedColor, required this.onColorSelected});

  /// 36 цветов: насыщенные, светлые и приглушённые оттенки по кругу + нейтральные.
  static const List<Color> _colors = [
    // Насыщенные
    Color(0xFF7B61FF), Color(0xFF5B5BF7), Color(0xFF3D8BFF), Color(0xFF0EA5E9),
    Color(0xFF14B8C8), Color(0xFF19D3A2), Color(0xFF22C55E), Color(0xFF84CC16),
    Color(0xFFFACC15), Color(0xFFFFB020), Color(0xFFFF8A3D), Color(0xFFFF6B6B),
    Color(0xFFF43F5E), Color(0xFFFF5C9E), Color(0xFFE879F9), Color(0xFFC86BFA),
    // Светлые
    Color(0xFFB4A7FF), Color(0xFF93C5FD), Color(0xFF7DD3FC), Color(0xFF6EE7D2),
    Color(0xFF86EFAC), Color(0xFFFDE68A), Color(0xFFFDBA74), Color(0xFFFCA5A5),
    Color(0xFFF9A8D4), Color(0xFFD8B4FE),
    // Приглушённые и тёмные
    Color(0xFF4338CA), Color(0xFF1D4ED8), Color(0xFF0F766E), Color(0xFF15803D),
    Color(0xFFB45309), Color(0xFFB91C1C), Color(0xFF9D174D), Color(0xFF8D6E63),
    // Нейтральные
    Color(0xFF8D99AE), Color(0xFF4E5D78),
  ];

  bool get _isCustom => !_colors.any((c) => c.toARGB32() == selectedColor);

  Future<void> _pickCustom(BuildContext context) async {
    final color = await showDialog<Color>(
      context: context,
      builder: (_) => _CustomColorDialog(initial: Color(selectedColor)),
    );
    if (color != null) onColorSelected(color.toARGB32());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final p = AppPalette.of(context);

    Widget swatch(
        {required Color color, required bool selected, required VoidCallback onTap, Widget? icon, String? tooltip}) {
      final circle = InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: AnimatedContainer(
          duration: AppMotion.spatialFast.duration,
          curve: AppMotion.spatialFast,
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: selected ? onSurface : Colors.transparent, width: 3),
          ),
          child: icon ?? (selected ? const Icon(Icons.check_rounded, color: Colors.white, size: 18) : null),
        ),
      );
      return tooltip == null ? circle : Tooltip(message: tooltip, child: circle);
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final color in _colors)
          swatch(
            color: color,
            selected: selectedColor == color.toARGB32(),
            onTap: () => onColorSelected(color.toARGB32()),
          ),
        // Свой цвет: показывает выбранный нестандартный цвет или радугу.
        Container(
          decoration: _isCustom
              ? null
              : const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(colors: [
                    Color(0xFFFF5C7A),
                    Color(0xFFFFB020),
                    Color(0xFF84CC16),
                    Color(0xFF14B8C8),
                    Color(0xFF3D8BFF),
                    Color(0xFFC86BFA),
                    Color(0xFFFF5C7A),
                  ]),
                ),
          child: swatch(
            color: _isCustom ? Color(selectedColor) : Colors.transparent,
            selected: _isCustom,
            tooltip: l10n.customColor,
            icon: _isCustom
                ? const Icon(Icons.colorize_rounded, color: Colors.white, size: 18)
                : Icon(Icons.add_rounded, color: p.card, size: 20),
            onTap: () => _pickCustom(context),
          ),
        ),
      ],
    );
  }
}

/// Выбор любого цвета: оттенок и яркость, насыщенность фиксирована — чтобы цвет
/// всегда хорошо смотрелся в обеих темах.
class _CustomColorDialog extends StatefulWidget {
  final Color initial;
  const _CustomColorDialog({required this.initial});

  @override
  State<_CustomColorDialog> createState() => _CustomColorDialogState();
}

class _CustomColorDialogState extends State<_CustomColorDialog> {
  late double _hue = HSLColor.fromColor(widget.initial).hue;
  late double _lightness = HSLColor.fromColor(widget.initial).lightness.clamp(0.25, 0.8);

  Color get _color => HSLColor.fromAHSL(1, _hue, 0.75, _lightness).toColor();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(l10n.customColor),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CategoryAvatar(color: _color, icon: Icons.shopping_bag_rounded, size: 56),
                  const SizedBox(width: 16),
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(color: _color, shape: BoxShape.circle),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(l10n.hue, style: theme.textTheme.labelLarge),
            _GradientSlider(
              value: _hue / 360,
              colors: [for (var h = 0; h <= 360; h += 30) HSLColor.fromAHSL(1, h.toDouble(), 0.75, 0.55).toColor()],
              onChanged: (v) => setState(() => _hue = v * 360),
            ),
            const SizedBox(height: 12),
            Text(l10n.brightness, style: theme.textTheme.labelLarge),
            _GradientSlider(
              value: (_lightness - 0.25) / 0.55,
              colors: [
                HSLColor.fromAHSL(1, _hue, 0.75, 0.25).toColor(),
                HSLColor.fromAHSL(1, _hue, 0.75, 0.55).toColor(),
                HSLColor.fromAHSL(1, _hue, 0.75, 0.8).toColor(),
              ],
              onChanged: (v) => setState(() => _lightness = 0.25 + v * 0.55),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, _color), child: Text(l10n.save)),
      ],
    );
  }
}

class _GradientSlider extends StatelessWidget {
  final double value;
  final List<Color> colors;
  final ValueChanged<double> onChanged;

  const _GradientSlider({required this.value, required this.colors, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            left: 12,
            right: 12,
            child: Center(
              child: Container(
                height: 12,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  gradient: LinearGradient(colors: colors),
                ),
              ),
            ),
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 0,
              activeTrackColor: Colors.transparent,
              inactiveTrackColor: Colors.transparent,
              thumbColor: Colors.white,
              overlayColor: Colors.white24,
            ),
            child: Slider(value: value.clamp(0.0, 1.0), onChanged: onChanged),
          ),
        ],
      ),
    );
  }
}

class _EditExpenseCategoryDialog extends StatefulWidget {
  final ExpenseCategory? existing;
  final List<AccumulationCategory> accumulationCategories;
  final void Function(ExpenseCategory) onSave;
  final VoidCallback? onDelete;

  const _EditExpenseCategoryDialog({
    this.existing,
    required this.accumulationCategories,
    required this.onSave,
    this.onDelete,
  });

  @override
  State<_EditExpenseCategoryDialog> createState() => _EditExpenseCategoryDialogState();
}

class _EditExpenseCategoryDialogState extends State<_EditExpenseCategoryDialog> {
  late final TextEditingController _nameCtrl = TextEditingController(text: widget.existing?.name);
  late final TextEditingController _limitCtrl =
      TextEditingController(text: widget.existing == null ? '' : formatAmountInput(widget.existing!.limit));
  late String? _selectedAccumulationId = widget.existing?.linkedAccumulationId;
  late int _selectedColorValue = widget.existing?.colorValue ?? 0xFF7B61FF;
  String? _nameError;
  String? _limitError;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _limitCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    final name = _nameCtrl.text.trim();
    final limitText = _limitCtrl.text.trim();
    final limit = limitText.isEmpty ? 0.0 : parseMoney(limitText);
    setState(() {
      _nameError = name.isEmpty ? l10n.name : null;
      _limitError = (limit == null || limit < 0) ? l10n.enterValidNumber : null;
    });
    if (_nameError != null || _limitError != null) return;

    widget.onSave(ExpenseCategory(
      id: widget.existing?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      limit: limit!,
      linkedAccumulationId: _selectedAccumulationId,
      description: widget.existing?.description,
      colorValue: _selectedColorValue,
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    // Привязка к удалённой копилке не должна ломать выпадающий список.
    final linkExists = widget.accumulationCategories.any((a) => a.id == _selectedAccumulationId);

    return AlertDialog(
      title: Text(widget.existing == null ? l10n.addCategory : l10n.editCategory),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _nameCtrl,
                autofocus: widget.existing == null,
                decoration: InputDecoration(labelText: l10n.name, errorText: _nameError),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _limitCtrl,
                decoration: InputDecoration(
                  labelText: l10n.spendingLimit,
                  suffixText: context.currencySymbol,
                  errorText: _limitError,
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                initialValue: linkExists ? _selectedAccumulationId : null,
                decoration: InputDecoration(labelText: l10n.linkedToSavings),
                items: [
                  DropdownMenuItem(value: null, child: Text(l10n.noLink)),
                  ...widget.accumulationCategories.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name))),
                ],
                onChanged: (v) => setState(() => _selectedAccumulationId = v),
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, size: 16, color: p.muted),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l10n.linkInfo, style: theme.textTheme.bodySmall)),
                ],
              ),
              const SizedBox(height: 20),
              Text(l10n.color, style: theme.textTheme.titleSmall),
              const SizedBox(height: 10),
              _ColorPicker(
                selectedColor: _selectedColorValue,
                onColorSelected: (val) => setState(() => _selectedColorValue = val),
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (widget.onDelete != null)
          TextButton(
            onPressed: () {
              widget.onDelete!();
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: p.danger),
            child: Text(l10n.delete),
          ),
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}

class _EditAccumulationCategoryDialog extends StatefulWidget {
  final AccumulationCategory? existing;
  final void Function(AccumulationCategory) onSave;
  final VoidCallback? onDelete;

  const _EditAccumulationCategoryDialog({this.existing, required this.onSave, this.onDelete});

  @override
  State<_EditAccumulationCategoryDialog> createState() => _EditAccumulationCategoryDialogState();
}

class _EditAccumulationCategoryDialogState extends State<_EditAccumulationCategoryDialog> {
  late final TextEditingController _nameCtrl = TextEditingController(text: widget.existing?.name);
  late final TextEditingController _balanceCtrl = TextEditingController(
    text: widget.existing == null ? '' : formatAmountInput(widget.existing!.currentBalance),
  );
  late final TextEditingController _targetCtrl = TextEditingController(
    text: (widget.existing?.targetAmount ?? 0) == 0 ? '' : formatAmountInput(widget.existing!.targetAmount),
  );
  late int _selectedColorValue = widget.existing?.colorValue ?? 0xFF19D3A2;
  String? _nameError;
  String? _amountError;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _balanceCtrl.dispose();
    _targetCtrl.dispose();
    super.dispose();
  }

  double? _parseOptional(TextEditingController c) {
    final text = c.text.trim();
    return text.isEmpty ? 0.0 : parseMoney(text);
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    final name = _nameCtrl.text.trim();
    final balance = _parseOptional(_balanceCtrl);
    final target = _parseOptional(_targetCtrl);
    setState(() {
      _nameError = name.isEmpty ? l10n.name : null;
      _amountError = (balance == null || target == null || target < 0) ? l10n.enterValidNumber : null;
    });
    if (_nameError != null || _amountError != null) return;

    widget.onSave(AccumulationCategory(
      id: widget.existing?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      currentBalance: balance!,
      targetAmount: target!,
      description: widget.existing?.description,
      colorValue: _selectedColorValue,
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);

    return AlertDialog(
      title: Text(widget.existing == null ? l10n.addSavings : l10n.editSavingsCategory),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _nameCtrl,
                autofocus: widget.existing == null,
                decoration: InputDecoration(labelText: l10n.name, errorText: _nameError),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _balanceCtrl,
                decoration: InputDecoration(
                  labelText: l10n.currentBalance,
                  suffixText: context.currencySymbol,
                  errorText: _amountError,
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _targetCtrl,
                decoration: InputDecoration(
                  labelText: l10n.targetAmount,
                  hintText: l10n.noTarget,
                  suffixText: context.currencySymbol,
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 20),
              Text(l10n.color, style: theme.textTheme.titleSmall),
              const SizedBox(height: 10),
              _ColorPicker(
                selectedColor: _selectedColorValue,
                onColorSelected: (val) => setState(() => _selectedColorValue = val),
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (widget.onDelete != null)
          TextButton(
            onPressed: () {
              widget.onDelete!();
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: p.danger),
            child: Text(l10n.delete),
          ),
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}
