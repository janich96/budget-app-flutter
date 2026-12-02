import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/watch/watch_snapshot.dart';
import '../wear_app.dart';
import '../widgets/wear_page.dart';
import 'expense_screens.dart';

/// Главный экран часов: остаток периода, кнопка записи траты, категории и копилки.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) context.store.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final snapshot = store.snapshot;
    if (!store.loaded) {
      return const WearPage(child: Center(child: CircularProgressIndicator()));
    }
    if (snapshot == null) return const _OpenOnPhone();

    final fraction = snapshot.limit <= 0 ? (snapshot.spent > 0 ? 1.0 : 0.0) : snapshot.spent / snapshot.limit;
    return WearPage(
      background: WearShape.of(context) ? _EdgeRing(fraction: fraction) : null,
      child: WearList(children: [
        _Summary(snapshot: snapshot),
        const SizedBox(height: 10),
        _AddExpenseButton(onPressed: () => Navigator.of(context).push(WearRoute((_) => const AmountScreen()))),
        if (snapshot.categories.isNotEmpty) ...[
          _SectionTitle(context.strings.categories),
          for (final category in snapshot.categories)
            _CategoryTile(
              category: category,
              onTap: () => Navigator.of(context).push(WearRoute((_) => AmountScreen(category: category))),
            ),
        ],
        if (snapshot.savings.isNotEmpty) ...[
          _SectionTitle(context.strings.savings),
          _BalanceTile(balance: snapshot.balance),
          for (final savings in snapshot.savings) _SavingsTile(savings: savings),
        ],
        const SizedBox(height: 8),
        _Footer(snapshot: snapshot),
      ]),
    );
  }
}

class _Summary extends StatelessWidget {
  final WatchSnapshot snapshot;

  const _Summary({required this.snapshot});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = context.strings;
    final locale = Localizations.localeOf(context).languageCode;
    final left = snapshot.left;
    final format = DateFormat.MMMd(locale);
    final period = '${format.format(snapshot.periodStart)} – ${format.format(snapshot.periodEnd)}';

    return Column(
      children: [
        Text(period, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 2),
        Text(
          left >= 0 ? strings.leftToSpend : strings.overspent,
          style: theme.textTheme.titleSmall?.copyWith(color: left >= 0 ? null : theme.colorScheme.error),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            context.money(left.abs()),
            style: theme.textTheme.displaySmall?.copyWith(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: left >= 0 ? theme.colorScheme.primary : theme.colorScheme.error,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        Text(
          strings.spentOf(context.money(snapshot.spent), context.money(snapshot.limit)),
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _AddExpenseButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _AddExpenseButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(shape: const StadiumBorder(), padding: const EdgeInsets.symmetric(horizontal: 16)),
        onPressed: onPressed,
        icon: const Icon(Icons.add_rounded),
        label: Text(context.strings.addExpense),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
    );
  }
}

/// Карточка-«чип» в стиле Wear OS: скруглённая плитка на всю ширину.
class _Chip extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  const _Chip({required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.fromLTRB(16, 9, 16, 9), child: child),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final WatchCategory category;
  final VoidCallback onTap;

  const _CategoryTile({required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = watchColor(category.color);
    final left = category.left;
    final fraction = category.limit <= 0 ? (category.spent > 0 ? 1.0 : 0.0) : category.spent / category.limit;

    return _Chip(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WearValueRow(
            dot: color,
            name: category.name,
            value: context.money(left),
            nameStyle: theme.textTheme.labelLarge,
            valueStyle: theme.textTheme.labelLarge?.copyWith(color: left < 0 ? theme.colorScheme.error : null),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: fraction.clamp(0.0, 1.0),
              minHeight: 3,
              color: left < 0 ? theme.colorScheme.error : color,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceTile extends StatelessWidget {
  final double balance;

  const _BalanceTile({required this.balance});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _Chip(
      child: WearValueRow(
        name: context.strings.balance,
        value: context.money(balance),
        nameStyle: theme.textTheme.labelLarge,
        valueStyle: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary),
      ),
    );
  }
}

class _SavingsTile extends StatelessWidget {
  final WatchSavings savings;

  const _SavingsTile({required this.savings});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pending = savings.pending;
    return _Chip(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WearValueRow(
            dot: watchColor(savings.color),
            name: savings.name,
            value: context.money(savings.balance),
            nameStyle: theme.textTheme.labelLarge,
            valueStyle: theme.textTheme.labelLarge,
          ),
          if (pending.abs() >= 0.5)
            Padding(
              padding: const EdgeInsets.only(left: 16, top: 2),
              child: Text(
                context.strings.atPeriodEnd('${pending > 0 ? '+' : ''}${context.money(pending)}'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: pending < 0 ? theme.colorScheme.error : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  final WatchSnapshot snapshot;

  const _Footer({required this.snapshot});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final store = context.store;
    final strings = context.strings;
    final style = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final time = DateFormat.Hm(Localizations.localeOf(context).languageCode).format(snapshot.updatedAt);

    return Column(
      children: [
        if (store.pending.isNotEmpty)
          Text(strings.waitingForPhone(store.pending.length), style: style, textAlign: TextAlign.center),
        if (store.connectedPhones == 0)
          Text(strings.phoneDisconnected, style: style?.copyWith(color: theme.colorScheme.error), textAlign: TextAlign.center),
        Text(strings.updated(time), style: style, textAlign: TextAlign.center),
        TextButton.icon(
          onPressed: store.refresh,
          icon: const Icon(Icons.sync_rounded, size: 18),
          label: Text(strings.refresh),
        ),
      ],
    );
  }
}

/// Нет данных с телефона: пользователь не вошёл, или телефон ещё не присылал снимок.
class _OpenOnPhone extends StatelessWidget {
  const _OpenOnPhone();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = context.strings;
    return WearPage(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.smartphone_rounded, color: theme.colorScheme.primary, size: 32),
              const SizedBox(height: 8),
              Text(strings.openOnPhone, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 8),
              FilledButton.tonal(onPressed: context.store.refresh, child: Text(strings.refresh)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Кольцо по краю круглого экрана: сколько лимита периода уже потрачено.
class _EdgeRing extends StatelessWidget {
  final double fraction;

  const _EdgeRing({required this.fraction});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: CustomPaint(
        painter: _EdgeRingPainter(
          fraction: fraction,
          track: scheme.surfaceContainerHighest,
          color: fraction > 1 ? scheme.error : scheme.primary,
        ),
      ),
    );
  }
}

class _EdgeRingPainter extends CustomPainter {
  final double fraction;
  final Color track;
  final Color color;

  _EdgeRingPainter({required this.fraction, required this.track, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 5.0;
    final rect = Rect.fromLTWH(0, 0, size.width, size.height).deflate(stroke / 2 + 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    // Дуга от «7 часов» до «5 часов» через верх; низ свободен под содержимое.
    const start = math.pi * 0.75;
    const sweep = math.pi * 1.5;
    canvas.drawArc(rect, start, sweep, false, paint..color = track);
    final value = fraction.clamp(0.0, 1.0);
    if (value > 0) canvas.drawArc(rect, start, sweep * value, false, paint..color = color);
  }

  @override
  bool shouldRepaint(_EdgeRingPainter old) => old.fraction != fraction || old.color != color || old.track != track;
}
