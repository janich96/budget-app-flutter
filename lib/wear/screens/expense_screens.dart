import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/currency/app_currency.dart';
import '../../features/watch/watch_snapshot.dart';
import '../wear_app.dart';
import '../widgets/wear_page.dart';

/// Ввод суммы траты. Если категория уже выбрана (нажали на неё на главном экране),
/// трата сразу записывается, иначе следующим шагом выбирается категория.
class AmountScreen extends StatefulWidget {
  final WatchCategory? category;

  const AmountScreen({super.key, this.category});

  @override
  State<AmountScreen> createState() => _AmountScreenState();
}

class _AmountScreenState extends State<AmountScreen> {
  String _input = '';
  bool _saving = false;

  static const _maxIntegerDigits = 9;

  double get _amount => double.tryParse(_input.replaceAll(',', '.')) ?? 0;

  String get _separator => Localizations.localeOf(context).languageCode == 'ru' ? ',' : '.';

  void _press(String key) {
    HapticFeedback.selectionClick();
    setState(() {
      if (key == '⌫') {
        if (_input.isNotEmpty) _input = _input.substring(0, _input.length - 1);
        return;
      }
      final parts = _input.split(RegExp('[.,]'));
      if (key == _separator) {
        if (parts.length == 1) _input = '${_input.isEmpty ? '0' : _input}$key';
        return;
      }
      if (parts.length == 2 && parts[1].length >= 2) return; // Не больше двух знаков после запятой.
      if (parts.length == 1 && parts[0].length >= _maxIntegerDigits) return;
      _input = _input == '0' ? key : '$_input$key';
    });
  }

  Future<void> _next() async {
    final amount = _amount;
    if (amount <= 0 || _saving) return;
    final category = widget.category;
    if (category == null) {
      await Navigator.of(context).push(WearRoute((_) => CategoryScreen(amount: amount)));
      return;
    }
    setState(() => _saving = true);
    await saveWatchExpense(context, category: category, amount: amount);
    if (mounted) setState(() => _saving = false);
  }

  String _display() {
    final currency = AppCurrency.fromCode(context.store.snapshot?.currency.code);
    final digits = _input.isEmpty ? '0' : _input;
    return currency.prefix ? '${currency.symbol}$digits' : '$digits ${currency.symbol}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    final round = WearShape.of(context);
    // На круглом экране углы срезаны — клавиатура уже и ниже края.
    final padding = round
        ? EdgeInsets.fromLTRB(size.width * 0.14, size.height * 0.08, size.width * 0.14, size.height * 0.1)
        : const EdgeInsets.all(6);
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', _separator, '0', '⌫'];
    final category = widget.category;

    return WearPage(
      child: Padding(
        padding: padding,
        child: Column(
          children: [
            if (category != null)
              Text(category.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(color: watchColor(category.color))),
            Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _display(),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: _input.isEmpty ? theme.colorScheme.onSurfaceVariant : theme.colorScheme.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                SizedBox.square(
                  dimension: 40,
                  child: IconButton.filled(
                    padding: EdgeInsets.zero,
                    tooltip: context.strings.done,
                    onPressed: _amount > 0 && !_saving ? _next : null,
                    icon: _saving
                        ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : Icon(category == null ? Icons.arrow_forward_rounded : Icons.check_rounded),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Column(
                children: [
                  for (var row = 0; row < 4; row++)
                    Expanded(
                      child: Row(
                        children: [
                          for (final key in keys.skip(row * 3).take(3))
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(2),
                                child: _Key(
                                  label: key,
                                  tooltip: key == '⌫' ? context.strings.delete : null,
                                  onPressed: () => _press(key),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Key extends StatelessWidget {
  final String label;
  final String? tooltip;
  final VoidCallback onPressed;

  const _Key({required this.label, required this.onPressed, this.tooltip});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final child = label == '⌫'
        ? const Icon(Icons.backspace_outlined, size: 18)
        : Text(label, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600));
    return Material(
      color: theme.colorScheme.surfaceContainerHigh,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Tooltip(message: tooltip ?? label, excludeFromSemantics: tooltip == null, child: Center(child: child)),
      ),
    );
  }
}

/// Выбор категории для уже введённой суммы.
class CategoryScreen extends StatefulWidget {
  final double amount;

  const CategoryScreen({super.key, required this.amount});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  bool _saving = false;

  Future<void> _pick(WatchCategory category) async {
    if (_saving) return;
    setState(() => _saving = true);
    await saveWatchExpense(context, category: category, amount: widget.amount);
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = context.strings;
    final categories = context.store.snapshot?.categories ?? const [];

    return WearPage(
      child: WearList(children: [
        Text(strings.chooseCategory, textAlign: TextAlign.center, style: theme.textTheme.labelLarge),
        Text(
          context.money(widget.amount),
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        if (categories.isEmpty)
          Text(strings.noCategories, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
        for (final category in categories)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Material(
              color: theme.colorScheme.surfaceContainerHigh,
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _saving ? null : () => _pick(category),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: WearValueRow(
                    dot: watchColor(category.color),
                    name: category.name,
                    value: context.money(category.left),
                    nameStyle: theme.textTheme.labelLarge,
                    valueStyle: theme.textTheme.labelMedium?.copyWith(
                      color: category.left < 0 ? theme.colorScheme.error : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

/// Записывает трату и показывает подтверждение; затем возвращает на главный экран.
Future<void> saveWatchExpense(BuildContext context, {required WatchCategory category, required double amount}) async {
  final navigator = Navigator.of(context);
  final ok = await context.store.addExpense(categoryId: category.id, amount: amount);
  // Успех и ошибка ощущаются по-разному (CONFIRM и REJECT в Android), не глядя на экран.
  ok ? HapticFeedback.successNotification() : HapticFeedback.errorNotification();
  await navigator.push(WearRoute((_) => _ConfirmationScreen(ok: ok, amount: amount, category: category)));
}

class _ConfirmationScreen extends StatefulWidget {
  final bool ok;
  final double amount;
  final WatchCategory category;

  const _ConfirmationScreen({required this.ok, required this.amount, required this.category});

  @override
  State<_ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends State<_ConfirmationScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1400), _close);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _close() {
    if (!mounted) return;
    final navigator = Navigator.of(context);
    if (widget.ok) {
      navigator.popUntil((route) => route.isFirst);
    } else {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = context.strings;
    final color = widget.ok ? theme.colorScheme.primary : theme.colorScheme.error;
    return WearPage(
      child: GestureDetector(
        onTap: _close,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.ok ? Icons.check_circle_rounded : Icons.error_rounded, color: color, size: 48),
              const SizedBox(height: 6),
              Text(widget.ok ? strings.saved : strings.notSaved, style: theme.textTheme.titleMedium),
              if (widget.ok)
                Text(
                  '${context.money(widget.amount)} · ${widget.category.name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
