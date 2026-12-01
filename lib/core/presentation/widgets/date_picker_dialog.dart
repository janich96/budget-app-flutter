import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';

/// Выбор даты в фирменном стиле: градиент выбранного дня, рамка у сегодняшнего,
/// недоступные дни приглушены.
Future<DateTime?> showAppDatePicker(
  BuildContext context, {
  required DateTime initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
}) {
  return showDialog<DateTime>(
    context: context,
    builder: (_) => _DatePickerDialog(
      initial: _day(initialDate),
      first: firstDate == null ? null : _day(firstDate),
      last: lastDate == null ? null : _day(lastDate),
    ),
  );
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

class _DatePickerDialog extends StatefulWidget {
  final DateTime initial;
  final DateTime? first;
  final DateTime? last;

  const _DatePickerDialog({required this.initial, this.first, this.last});

  @override
  State<_DatePickerDialog> createState() => _DatePickerDialogState();
}

class _DatePickerDialogState extends State<_DatePickerDialog> {
  late DateTime _month = DateTime(widget.initial.year, widget.initial.month);

  bool _allowed(DateTime day) =>
      (widget.first == null || !day.isBefore(widget.first!)) && (widget.last == null || !day.isAfter(widget.last!));

  /// В предыдущем месяце есть доступные дни, если текущий начинается позже первой допустимой даты.
  bool get _hasPrevious => widget.first == null || DateTime(_month.year, _month.month).isAfter(widget.first!);

  bool get _hasNext => widget.last == null || !DateTime(_month.year, _month.month + 1).isAfter(widget.last!);

  void _shift(int months) => setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final firstWeekday = MaterialLocalizations.of(context).firstDayOfWeekIndex; // 0 — воскресенье
    final today = _day(DateTime.now());

    final title = DateFormat.yMMMM(locale).format(_month);
    final monthTitle = title.isEmpty ? title : title[0].toUpperCase() + title.substring(1);

    // DateTime.weekday: 1 — понедельник … 7 — воскресенье.
    final startWeekday = firstWeekday == 0 ? 7 : firstWeekday;
    final leading = (_month.weekday - startWeekday) % 7;
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final weekdayNames = [
      for (var i = 0; i < 7; i++)
        DateFormat.E(locale).format(DateTime(2024, 1, startWeekday + i)), // 1 января 2024 — понедельник
    ];

    Widget cell(DateTime? day) {
      if (day == null) return const SizedBox.shrink();
      final allowed = _allowed(day);
      final selected = day == widget.initial;
      final isToday = day == today;
      final color = selected
          ? theme.colorScheme.onPrimary
          : allowed
              ? theme.colorScheme.onSurface
              : p.muted.withValues(alpha: 0.45);
      return Center(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: allowed ? () => Navigator.pop(context, day) : null,
            customBorder: const CircleBorder(),
            child: Ink(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? theme.colorScheme.primary : null,
                border: isToday && !selected ? Border.all(color: theme.colorScheme.primary, width: 1.5) : null,
              ),
              child: Center(
                child: Text(
                  '${day.day}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: color,
                    fontWeight: selected || isToday ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final cells = <DateTime?>[
      for (var i = 0; i < leading; i++) null,
      for (var d = 1; d <= daysInMonth; d++) DateTime(_month.year, _month.month, d),
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }

    return AlertDialog(
      contentPadding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      content: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: MaterialLocalizations.of(context).previousMonthTooltip,
                  onPressed: _hasPrevious ? () => _shift(-1) : null,
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Text(monthTitle, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).nextMonthTooltip,
                  onPressed: _hasNext ? () => _shift(1) : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final name in weekdayNames)
                  Expanded(
                    child: Center(child: Text(name, style: theme.textTheme.bodySmall)),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            for (var row = 0; row < cells.length ~/ 7; row++)
              SizedBox(
                height: 44,
                child: Row(
                  children: [for (var col = 0; col < 7; col++) Expanded(child: cell(cells[row * 7 + col]))],
                ),
              ),
          ],
        ),
      ),
      actions: [
        if (_allowed(today)) TextButton(onPressed: () => Navigator.pop(context, today), child: Text(l10n.today)),
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
      ],
    );
  }
}
