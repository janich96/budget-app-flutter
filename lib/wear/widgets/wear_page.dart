import 'dart:math' as math;

import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Форма экрана часов: круглый или прямоугольный.
class WearShape extends InheritedWidget {
  final bool isRound;

  const WearShape({super.key, required this.isRound, required super.child});

  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<WearShape>()?.isRound ?? true;

  /// Отступы содержимого списка: на круглом экране края срезаны, поэтому
  /// первый и последний элементы стоят ближе к центру.
  static EdgeInsets listPadding(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return of(context)
        ? EdgeInsets.fromLTRB(size.width * 0.1, size.height * 0.16, size.width * 0.1, size.height * 0.22)
        : const EdgeInsets.fromLTRB(8, 12, 8, 24);
  }

  @override
  bool updateShouldNotify(WearShape oldWidget) => oldWidget.isRound != isRound;
}

/// Прокрутка списков коронкой и безелем. Flutter не получает вращение коронки
/// (SOURCE_ROTARY_ENCODER), поэтому MainActivity (wear) передаёт его по каналу `budget/rotary`.
/// Дальше всё во Flutter: прокручивается список открытого сейчас экрана — плавно и со щелчками
/// вибрации, а на краю списка — с упором, как в нативных списках Wear OS.
abstract final class RotaryInput {
  static const _channel = MethodChannel('budget/rotary');
  static final _lists = <_WearListState>[];

  static void initialize() {
    _channel.setMethodCallHandler((call) async {
      if (call.method != 'scroll') return;
      final delta = (call.arguments as num?)?.toDouble() ?? 0;
      for (final list in _lists.reversed) {
        if (list._receivesRotary) {
          list._rotate(delta);
          return;
        }
      }
    });
  }

  /// Щелчок прокрутки и упор у края — системной вибрацией прокрутки коронкой (RotaryHaptics.kt):
  /// HapticFeedback.selectionClick() даёт CLOCK_TICK, а он на часах слабее системных тиков.
  static Future<void> _haptic(String type, Future<void> Function() fallback) async {
    try {
      if (await _channel.invokeMethod<bool>(type) == true) return;
    } on MissingPluginException {
      // Не часы с MainActivity (wear) — например, тесты.
    }
    await fallback();
  }

  static void _tick() => _haptic('tick', HapticFeedback.selectionClick);

  static void _limit() => _haptic('limit', HapticFeedback.heavyImpact);
}

/// Прокручиваемый список экрана часов: отступы под форму экрана и прокрутка коронкой.
class WearList extends StatefulWidget {
  final List<Widget> children;

  const WearList({super.key, required this.children});

  @override
  State<WearList> createState() => _WearListState();
}

class _WearListState extends State<WearList> with SingleTickerProviderStateMixin {
  /// Расстояние прокрутки между щелчками вибрации. Шаг безеля Galaxy Watch больше —
  /// там щёлкает каждый шаг; коронка Pixel Watch шлёт мелкие сдвиги и щёлкает реже.
  static const _tickDistance = 24.0;

  /// Постоянная времени, с которой список догоняет коронку (в секундах): за кадр он проходит
  /// долю 1 − e^(−dt/τ) оставшегося пути. Список идёт вслед за коронкой без задержки,
  /// а крупные шаги безеля и редкие сдвиги при медленном вращении сглаживаются.
  static const _followTime = 0.035;

  final _controller = ScrollController();
  late final Ticker _follower = createTicker(_follow);
  ModalRoute<Object?>? _route;

  /// Куда едет список после последнего поворота; null — коронка не крутится.
  double? _target;
  Duration? _lastFrame;
  double _sinceTick = 0;

  /// Упор уже отработан вибрацией — повторяется, только когда список отъедет от края.
  bool _atLimit = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
    RotaryInput._lists.add(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  @override
  void dispose() {
    RotaryInput._lists.remove(this);
    _follower.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Коронка крутит только список верхнего экрана, а не тот, что под ним.
  bool get _receivesRotary => mounted && _controller.hasClients && (_route?.isCurrent ?? true);

  void _onScroll() {
    // Список сдвинули пальцем от края — следующий упор снова отзовётся вибрацией.
    final position = _controller.position;
    if (_target == null && position.pixels > position.minScrollExtent && position.pixels < position.maxScrollExtent) {
      _atLimit = false;
    }
  }

  void _rotate(double delta) {
    final position = _controller.position;
    // Список ещё летит после смахивания — останавливаем: дальше его ведёт коронка.
    if (_target == null && position.isScrollingNotifier.value) _controller.jumpTo(position.pixels);
    final from = _target ?? position.pixels;
    final wanted = from + delta;
    final to = wanted.clamp(position.minScrollExtent, position.maxScrollExtent);

    if (to != from) {
      _atLimit = false;
      _sinceTick += (to - from).abs();
      if (_sinceTick >= _tickDistance) {
        _sinceTick %= _tickDistance;
        RotaryInput._tick();
      }
      // Не анимация на каждый поворот: коронка шлёт события чаще, чем рисуются кадры, и
      // новая анимация отменяла бы прежнюю раньше, чем та сдвинет список. Здесь только
      // цель, а двигает список [_follow] — каждый кадр.
      _target = to;
      if (!_follower.isActive) _follower.start();
    }
    if (wanted != to && !_atLimit) {
      _atLimit = true;
      _sinceTick = 0;
      RotaryInput._limit();
    }
  }

  void _follow(Duration elapsed) {
    final target = _target;
    if (target == null || !_controller.hasClients) return _stopFollowing();
    final position = _controller.position;
    // Список взяли пальцем — коронка ему не мешает.
    if (position.isScrollingNotifier.value) return _stopFollowing();

    final last = _lastFrame;
    _lastFrame = elapsed;
    final dt = last == null ? 1 / 60 : (elapsed - last).inMicroseconds / Duration.microsecondsPerSecond;
    final remaining = target - position.pixels;
    if (remaining.abs() < 0.5) {
      _controller.jumpTo(target);
      return _stopFollowing();
    }
    _controller.jumpTo(position.pixels + remaining * (1 - math.exp(-dt / _followTime)));
  }

  void _stopFollowing() {
    _target = null;
    _lastFrame = null;
    _follower.stop();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: _controller,
      padding: WearShape.listPadding(context),
      children: widget.children,
    );
  }
}

/// Экран часов: чёрный фон (OLED, тёмный интерфейс Wear OS) и содержимое.
/// Смахивание назад — в [WearRoute].
class WearPage extends StatelessWidget {
  final Widget child;

  /// Рисуется под содержимым (например, кольцо прогресса).
  final Widget? background;

  const WearPage({super.key, required this.child, this.background});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (background case final background?) background,
          Material(type: MaterialType.transparency, child: child),
        ],
      ),
    );
  }
}

/// Маршрут экрана часов, как в Wear OS: новый экран выезжает справа поверх затемнённого
/// прежнего, а смахивание вправо тянет его обратно — под пальцем виден экран, куда вернёшься.
/// Жест управляет анимацией самого маршрута (как «назад» на iOS во Flutter), поэтому
/// системная кнопка «назад» и смахивание выглядят одинаково. На первом экране смахивание
/// закрывает приложение.
class WearRoute<T> extends PageRoute<T> {
  final WidgetBuilder builder;

  WearRoute(this.builder, {super.settings});

  static const _scrim = 0.6;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 220);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 180);

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) =>
      builder(context);

  @override
  Widget buildTransitions(
      BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    final gesture = navigator!.userGestureInProgressNotifier;
    return _WearSwipeBack(
      route: this,
      child: ValueListenableBuilder(
        valueListenable: gesture,
        // Пока ведёт палец — экран идёт за ним без сглаживания.
        builder: (context, dragging, child) => SlideTransition(
          position: animation.drive(Tween(begin: const Offset(1, 0), end: Offset.zero)
              .chain(CurveTween(curve: dragging ? Curves.linear : Curves.easeOutCubic))),
          child: child,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            child,
            // Экран, поверх которого открыт следующий, затемнён; при смахивании — светлеет.
            IgnorePointer(
              child: FadeTransition(
                opacity: secondaryAnimation.drive(Tween(begin: 0, end: _scrim)),
                child: const ColoredBox(color: Colors.black),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _startUserGesture() => navigator!.didStartUserGesture();

  void _drag(double fraction) => controller!.value -= fraction;

  void _endUserGesture({required bool dismiss}) {
    final navigator = this.navigator!;
    final controller = this.controller!;
    if (dismiss) {
      navigator.pop();
    } else {
      controller.animateTo(1, duration: reverseTransitionDuration, curve: Curves.easeOut);
    }
    if (controller.isAnimating) {
      late AnimationStatusListener listener;
      listener = (_) {
        navigator.didStopUserGesture();
        controller.removeStatusListener(listener);
      };
      controller.addStatusListener(listener);
    } else {
      navigator.didStopUserGesture();
    }
  }
}

class _WearSwipeBack extends StatefulWidget {
  final WearRoute<Object?> route;
  final Widget child;

  const _WearSwipeBack({required this.route, required this.child});

  @override
  State<_WearSwipeBack> createState() => _WearSwipeBackState();
}

class _WearSwipeBackState extends State<_WearSwipeBack> with SingleTickerProviderStateMixin {
  /// Смахивание с первого экрана: 0 — на месте, 1 — уехал (приложение закрывается).
  late final _exit = AnimationController(vsync: this, duration: const Duration(milliseconds: 180));
  _Swipe _swipe = _Swipe.none;

  static const _dismissFraction = 0.3;
  static const _dismissVelocity = 700.0;

  @override
  void dispose() {
    _exit.dispose();
    super.dispose();
  }

  WearRoute<Object?> get _route => widget.route;

  void _onStart(DragStartDetails _) {
    final navigator = _route.navigator;
    if (navigator == null || !_route.isCurrent || navigator.userGestureInProgress) return;
    if (_route.isFirst) {
      _exit.stop();
      _swipe = _Swipe.exit;
    } else if (_route.animation!.isCompleted) {
      _route._startUserGesture();
      _swipe = _Swipe.back;
    }
  }

  void _onUpdate(DragUpdateDetails details) {
    final fraction = details.primaryDelta! / context.size!.width;
    switch (_swipe) {
      case _Swipe.exit:
        _exit.value += fraction;
      case _Swipe.back:
        _route._drag(fraction);
      case _Swipe.none:
        break;
    }
  }

  Future<void> _onEnd(DragEndDetails details) async {
    final velocity = details.primaryVelocity ?? 0;
    final swipe = _swipe;
    _swipe = _Swipe.none;
    switch (swipe) {
      case _Swipe.back:
        final travelled = 1 - _route.animation!.value;
        _route._endUserGesture(dismiss: travelled > _dismissFraction || velocity > _dismissVelocity);
      case _Swipe.exit:
        if (_exit.value > _dismissFraction || velocity > _dismissVelocity) {
          await _exit.animateTo(1, curve: Curves.easeOut);
          await SystemNavigator.pop();
        } else {
          await _exit.animateBack(0, curve: Curves.easeOut);
        }
      case _Swipe.none:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: _onStart,
      onHorizontalDragUpdate: _onUpdate,
      onHorizontalDragEnd: _onEnd,
      onHorizontalDragCancel: () => _onEnd(DragEndDetails(primaryVelocity: 0)),
      child: AnimatedBuilder(
        animation: _exit,
        builder: (context, child) => Opacity(
          opacity: 1 - _exit.value,
          child: FractionalTranslation(translation: Offset(_exit.value, 0), child: child),
        ),
        child: widget.child,
      ),
    );
  }
}

enum _Swipe { none, exit, back }

/// Строка «цвет · название · сумма»: название обрезается многоточием, а длинная
/// сумма сжимается, но остаётся видна целиком — даже на экране 192 dp.
class WearValueRow extends StatelessWidget {
  final Color? dot;
  final String name;
  final String value;
  final TextStyle? nameStyle;
  final TextStyle? valueStyle;

  const WearValueRow({super.key, this.dot, required this.name, required this.value, this.nameStyle, this.valueStyle});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          if (dot != null) ...[
            Container(width: 8, height: 8, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
            const SizedBox(width: 8),
          ],
          Expanded(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: nameStyle)),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.55),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(value, style: valueStyle?.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
            ),
          ),
        ],
      ),
    );
  }
}
