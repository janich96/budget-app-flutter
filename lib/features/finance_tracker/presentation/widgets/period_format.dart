import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../domain/entities/budget_settings.dart';
import '../../domain/entities/week_entry.dart';

String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

String _locale(BuildContext context) => Localizations.localeOf(context).languageCode;

/// «Декабрь 2026», «1–7 дек.», «28 нояб. – 4 дек.»; год — только если он не текущий.
String formatPeriod(BuildContext context, DateTime start, DateTime end) {
  final locale = _locale(context);
  final s = dateOnly(start);
  final e = dateOnly(end);
  final nextDay = DateTime(e.year, e.month, e.day + 1);
  final wholeMonth = s.day == 1 && nextDay.day == 1 && s.month == e.month && s.year == e.year;
  if (wholeMonth) return _capitalize(DateFormat('LLLL y', locale).format(s));

  final showYear = s.year != DateTime.now().year || e.year != DateTime.now().year;
  final dayMonth = DateFormat('d MMM', locale);
  final year = showYear ? ' ${e.year}' : '';
  if (s.year == e.year && s.month == e.month) return '${s.day}–${dayMonth.format(e)}$year';
  return '${dayMonth.format(s)} – ${dayMonth.format(e)}$year';
}

String formatRange(BuildContext context, PeriodRange range) => formatPeriod(context, range.start, range.end);

String formatDate(BuildContext context, DateTime date) => DateFormat('d MMM y', _locale(context)).format(date);

String weekdayName(BuildContext context, int weekday) {
  // 1 января 2024 — понедельник.
  return _capitalize(DateFormat.EEEE(_locale(context)).format(DateTime(2024, 1, weekday)));
}

String periodTypeLabel(AppLocalizations l10n, BudgetSettings settings) => switch (settings.periodType) {
      BudgetPeriodType.week => l10n.periodWeek,
      BudgetPeriodType.twoWeeks => l10n.periodTwoWeeks,
      BudgetPeriodType.month => l10n.periodMonth,
      BudgetPeriodType.days => l10n.daysCount(settings.customDays),
    };

/// Короткое описание настроек периода для списка настроек.
String periodDescription(BuildContext context, BudgetSettings settings) {
  final l10n = AppLocalizations.of(context);
  final type = periodTypeLabel(l10n, settings);
  final detail = switch (settings.periodType) {
    BudgetPeriodType.week => weekdayName(context, settings.anchor.weekday),
    BudgetPeriodType.month => l10n.dayOfMonth(settings.monthStartDay),
    BudgetPeriodType.twoWeeks || BudgetPeriodType.days =>
      '${l10n.periodStartsFrom.toLowerCase()} ${formatDate(context, settings.anchor)}',
  };
  return '$type · $detail';
}

/// Запись, которая точно покрывает этот период (сравниваются даты без времени).
WeekEntry? entryForPeriod(List<WeekEntry> entries, PeriodRange range) {
  for (final entry in entries) {
    if (dateOnly(entry.startDate) == range.start && dateOnly(entry.endDate) == range.end) return entry;
  }
  return null;
}
