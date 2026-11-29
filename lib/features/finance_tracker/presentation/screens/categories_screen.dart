import 'package:budget_app/core/l10n/app_localizations.dart';
import 'package:budget_app/core/currency/money_format.dart';
import 'package:budget_app/core/utils/money.dart';
import 'package:budget_app/core/presentation/widgets/bouncy_tap.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/accumulation_category.dart';
import '../../domain/entities/expense_category.dart';
import '../cubit/finance_cubit.dart';
import '../cubit/finance_state.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.categories, style: const TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
          bottom: TabBar(
            dividerColor: Colors.transparent,
            indicatorSize: TabBarIndicatorSize.label,
            indicatorWeight: 3,
            splashBorderRadius: BorderRadius.circular(20),
            tabs: [
              Tab(text: l10n.expensesTab),
              Tab(text: l10n.savingsTab),
            ],
          ),
        ),
        body: BlocBuilder<FinanceCubit, FinanceState>(
          builder: (context, state) {
            return state.maybeWhen(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (m) => Center(child: Text(l10n.error(m))),
              loaded: (expenses, accumulations, _, __) {
                return TabBarView(
                  children: [
                    _ExpenseCategoriesList(expenses: expenses, accumulations: accumulations),
                    _AccumulationCategoriesList(accumulations: accumulations),
                  ],
                );
              },
              orElse: () => Center(child: Text(l10n.loading)),
            );
          },
        ),
      ),
    );
  }
}

class _ColorPicker extends StatelessWidget {
  final int selectedColor;
  final ValueChanged<int> onColorSelected;

  const _ColorPicker({
    required this.selectedColor,
    required this.onColorSelected,
  });

  static const List<Color> _colors = [
    Color(0xFF1E88E5),
    Color(0xFFE53935),
    Color(0xFF43A047),
    Color(0xFFFB8C00),
    Color(0xFF8E24AA),
    Color(0xFF00ACC1),
    Color(0xFFD81B60),
    Color(0xFFF9A825),
    Color(0xFF3949AB),
    Color(0xFF00897B),
    Color(0xFF5E35B1),
    Color(0xFFF4511E),
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _colors.map((color) {
        final isSelected = selectedColor == color.toARGB32();
        return GestureDetector(
          onTap: () => onColorSelected(color.toARGB32()),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: isSelected ? Border.all(color: Colors.black, width: 3) : Border.all(color: Colors.grey.withValues(alpha: 0.3)),
            ),
            child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
          ),
        );
      }).toList(),
    );
  }
}

class _ExpenseCategoriesList extends StatelessWidget {
  final List<ExpenseCategory> expenses;
  final List<AccumulationCategory> accumulations;

  const _ExpenseCategoriesList({
    required this.expenses,
    required this.accumulations,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ...expenses.asMap().entries.map((entry) {
          final index = entry.key;
          final e = entry.value;
          return TweenAnimationBuilder<double>(
            duration: Duration(milliseconds: 300 + (index * 50)),
            tween: Tween(begin: 0.0, end: 1.0),
            curve: Curves.easeOut,
            builder: (context, value, child) => Opacity(
              opacity: value,
              child: Transform.translate(offset: Offset(0, 10 * (1 - value)), child: child),
            ),
            child: _ExpenseCategoryTile(category: e, accumulations: accumulations),
          );
        }),
        if (expenses.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(child: Text(l10n.noExpenseCategories, textAlign: TextAlign.center)),
          ),
        const SizedBox(height: 16),
        BouncyTap(
          onTap: () => _showEditExpenseDialog(context, null, accumulations),
          child: IgnorePointer(
            child: FilledButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add),
              label: Text(l10n.addExpenseCategory),
            ),
          ),
        ),
      ],
    );
  }

  void _showEditExpenseDialog(BuildContext context, ExpenseCategory? existing, List<AccumulationCategory> accumulationCategories) {
    showDialog(
      context: context,
      builder: (_) => _EditExpenseCategoryDialog(
        existing: existing,
        accumulationCategories: accumulationCategories,
        onSave: (category) => context.read<FinanceCubit>().saveExpenseCategory(category),
        onDelete: existing != null ? () => context.read<FinanceCubit>().deleteExpenseCategory(existing.id) : null,
      ),
    );
  }
}

class _AccumulationCategoriesList extends StatelessWidget {
  final List<AccumulationCategory> accumulations;

  const _AccumulationCategoriesList({required this.accumulations});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ...accumulations.asMap().entries.map((entry) {
          final index = entry.key;
          final a = entry.value;
          return TweenAnimationBuilder<double>(
            duration: Duration(milliseconds: 300 + (index * 50)),
            tween: Tween(begin: 0.0, end: 1.0),
            curve: Curves.easeOut,
            builder: (context, value, child) => Opacity(
              opacity: value,
              child: Transform.translate(offset: Offset(0, 10 * (1 - value)), child: child),
            ),
            child: _AccumulationCategoryTile(category: a),
          );
        }),
        if (accumulations.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(child: Text(l10n.noSavingsCategories, textAlign: TextAlign.center)),
          ),
        const SizedBox(height: 16),
        BouncyTap(
          onTap: () => _showEditAccumulationDialog(context, null),
          child: IgnorePointer(
            child: FilledButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add),
              label: Text(l10n.addAccumulation),
            ),
          ),
        ),
      ],
    );
  }

  void _showEditAccumulationDialog(BuildContext context, AccumulationCategory? existing) {
    showDialog(
      context: context,
      builder: (_) => _EditAccumulationCategoryDialog(
        existing: existing,
        onSave: (category) => context.read<FinanceCubit>().saveAccumulationCategory(category),
        onDelete: existing != null ? () => context.read<FinanceCubit>().deleteAccumulationCategory(existing.id) : null,
      ),
    );
  }
}

class _ExpenseCategoryTile extends StatelessWidget {
  final ExpenseCategory category;
  final List<AccumulationCategory> accumulations;
  const _ExpenseCategoryTile({required this.category, required this.accumulations});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final linkedAcc = accumulations.cast<AccumulationCategory?>().firstWhere(
          (a) => a?.id == category.linkedAccumulationId,
          orElse: () => null,
        );
    final color = Color(category.colorValue);
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.18), shape: BoxShape.circle),
          child: Icon(Icons.payments_outlined, color: color),
        ),
        title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          '${l10n.limit}: ${context.money(category.limit)} • ${linkedAcc?.name ?? l10n.noLink}',
          style: theme.textTheme.bodySmall,
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit_outlined),
          onPressed: () {
            showDialog(
              context: context,
              builder: (_) => _EditExpenseCategoryDialog(
                existing: category,
                accumulationCategories: accumulations,
                onSave: (c) => context.read<FinanceCubit>().saveExpenseCategory(c),
                onDelete: () => context.read<FinanceCubit>().deleteExpenseCategory(category.id),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AccumulationCategoryTile extends StatelessWidget {
  final AccumulationCategory category;
  const _AccumulationCategoryTile({required this.category});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = Color(category.colorValue);
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.18), shape: BoxShape.circle),
          child: Icon(Icons.savings_outlined, color: color),
        ),
        title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          '${l10n.baseBalance}: ${context.money(category.currentBalance)}',
          style: theme.textTheme.bodySmall,
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit_outlined),
          onPressed: () {
            showDialog(
              context: context,
              builder: (_) => _EditAccumulationCategoryDialog(
                existing: category,
                onSave: (c) => context.read<FinanceCubit>().saveAccumulationCategory(c),
                onDelete: () => context.read<FinanceCubit>().deleteAccumulationCategory(category.id),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _EditExpenseCategoryDialog extends StatefulWidget {
  final ExpenseCategory? existing;
  final List<AccumulationCategory> accumulationCategories;
  final Function(ExpenseCategory) onSave;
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
  late final TextEditingController _nameCtrl;
  late final TextEditingController _limitCtrl;
  String? _selectedAccumulationId;
  late int _selectedColorValue;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.name);
    _limitCtrl = TextEditingController(text: widget.existing?.limit.toString() ?? '0');
    _selectedAccumulationId = widget.existing?.linkedAccumulationId;
    _selectedColorValue = widget.existing?.colorValue ?? Colors.blue.toARGB32();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _limitCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;

    final category = ExpenseCategory(
      id: widget.existing?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      limit: parseMoney(_limitCtrl.text) ?? 0,
      linkedAccumulationId: _selectedAccumulationId,
      colorValue: _selectedColorValue,
    );
    widget.onSave(category);
    Navigator.pop(context);
  }

  void _showAccumulationInfo() {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.howLinkWorks),
        content: Text(l10n.linkInfo),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.gotIt),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.existing == null ? l10n.addCategory : l10n.editExpense),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(labelText: l10n.name, border: const OutlineInputBorder()),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _limitCtrl,
              decoration: InputDecoration(
                labelText: l10n.spendingLimit,
                suffixText: context.currencySymbol,
                border: const OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              initialValue: _selectedAccumulationId,
              decoration: InputDecoration(labelText: l10n.linkedToSavings, border: const OutlineInputBorder()),
              items: [
                DropdownMenuItem(value: null, child: Text(l10n.noLink)),
                ...widget.accumulationCategories.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name))),
              ],
              onChanged: (v) => setState(() => _selectedAccumulationId = v),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, size: 18, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.linkInfo,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: l10n.howLinkWorks,
                  onPressed: _showAccumulationInfo,
                  icon: const Icon(Icons.help_outline, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(l10n.color, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _ColorPicker(
              selectedColor: _selectedColorValue,
              onColorSelected: (val) => setState(() => _selectedColorValue = val),
            ),
          ],
        ),
      ),
      actions: [
        if (widget.onDelete != null)
          TextButton(
            onPressed: () {
              widget.onDelete!();
              Navigator.pop(context);
            },
            child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}

class _EditAccumulationCategoryDialog extends StatefulWidget {
  final AccumulationCategory? existing;
  final Function(AccumulationCategory) onSave;
  final VoidCallback? onDelete;

  const _EditAccumulationCategoryDialog({this.existing, required this.onSave, this.onDelete});

  @override
  State<_EditAccumulationCategoryDialog> createState() => _EditAccumulationCategoryDialogState();
}

class _EditAccumulationCategoryDialogState extends State<_EditAccumulationCategoryDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _balanceCtrl;
  late final TextEditingController _targetCtrl;
  late int _selectedColorValue;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.name);
    _balanceCtrl = TextEditingController(text: widget.existing?.currentBalance.toString() ?? '0');
    _targetCtrl = TextEditingController(text: widget.existing?.targetAmount.toString() ?? '0');
    _selectedColorValue = widget.existing?.colorValue ?? Colors.green.toARGB32();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _balanceCtrl.dispose();
    _targetCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;

    final category = AccumulationCategory(
      id: widget.existing?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      currentBalance: parseMoney(_balanceCtrl.text) ?? 0,
      targetAmount: parseMoney(_targetCtrl.text) ?? 0,
      colorValue: _selectedColorValue,
    );
    widget.onSave(category);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.existing == null ? l10n.addSavings : l10n.editSavingsCategory),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(labelText: l10n.name, border: const OutlineInputBorder()),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _balanceCtrl,
              decoration: InputDecoration(
                labelText: l10n.currentBalance,
                suffixText: context.currencySymbol,
                border: const OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _targetCtrl,
              decoration: InputDecoration(
                labelText: l10n.targetAmount,
                hintText: l10n.noTarget,
                suffixText: context.currencySymbol,
                border: const OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 16),
            Text(l10n.color, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _ColorPicker(
              selectedColor: _selectedColorValue,
              onColorSelected: (val) => setState(() => _selectedColorValue = val),
            ),
          ],
        ),
      ),
      actions: [
        if (widget.onDelete != null)
          TextButton(
            onPressed: () {
              widget.onDelete!();
              Navigator.pop(context);
            },
            child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}
