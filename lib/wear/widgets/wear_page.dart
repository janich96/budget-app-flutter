import 'dart:math' as math;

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

/// Прокрутка списков коронкой и безелем: MainActivity (wear) передаёт их вращение по каналу
/// `budget/rotary`, а прокручивается самый верхний из открытых списков.
abstract final class RotaryInput {
  static const _channel = MethodChannel('budget/rotary');
  static final _controllers = <ScrollController>[];

  static void initialize() {
    _channel.setMethodCallHandler((call) async {
      if (call.method != 'scroll') return;
      final delta = (call.arguments as num?)?.toDouble() ?? 0;
      for (final controller in _controllers.reversed) {
        if (!controller.hasClients) continue;
        final position = controller.position;
        controller.jumpTo((position.pixels + delta).clamp(position.minScrollExtent, position.maxScrollExtent));
        return;
      }
    });
  }

  static void _register(ScrollController controller) => _controllers.add(controller);

  static void _unregister(ScrollController controller) => _controllers.remove(controller);
}

/// Прокручиваемый список экрана часов: отступы под форму экрана и прокрутка коронкой.
class WearList extends StatefulWidget {
  final List<Widget> children;

  const WearList({super.key, required this.children});

  @override
  State<WearList> createState() => _WearListState();
}

class _WearListState extends State<WearList> {
  final _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    RotaryInput._register(_controller);
  }

  @override
  void dispose() {
    RotaryInput._unregister(_controller);
    _controller.dispose();
    super.dispose();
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

/// Экран часов: чёрный фон и жест «смахнуть вправо — назад», как в Wear OS.
/// На первом экране смахивание закрывает приложение.
class WearPage extends StatefulWidget {
  final Widget child;

  /// Рисуется под содержимым и не смещается при смахивании (например, кольцо прогресса).
  final Widget? background;

  const WearPage({super.key, required this.child, this.background});

  @override
  State<WearPage> createState() => _WearPageState();
}

class _WearPageState extends State<WearPage> with SingleTickerProviderStateMixin {
  late final _settle = AnimationController(vsync: this, duration: const Duration(milliseconds: 180));
  double _dx = 0;
  double _from = 0;
  double _to = 0;

  @override
  void initState() {
    super.initState();
    _settle.addListener(() => setState(() => _dx = _from + (_to - _from) * Curves.easeOut.transform(_settle.value)));
  }

  @override
  void dispose() {
    _settle.dispose();
    super.dispose();
  }

  Future<void> _animateTo(double target) async {
    _from = _dx;
    _to = target;
    await _settle.forward(from: 0);
  }

  Future<void> _onDragEnd(DragEndDetails details) async {
    final width = MediaQuery.sizeOf(context).width;
    if (_dx > width * 0.3 || (details.primaryVelocity ?? 0) > 700) {
      await _animateTo(width);
      if (!mounted) return;
      final navigator = Navigator.of(context);
      if (navigator.canPop()) {
        navigator.pop();
      } else {
        await SystemNavigator.pop();
      }
    } else {
      await _animateTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (widget.background != null) widget.background!,
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragStart: (_) => _settle.stop(),
            onHorizontalDragUpdate: (d) => setState(() => _dx = math.max(0, _dx + d.delta.dx)),
            onHorizontalDragEnd: _onDragEnd,
            child: Opacity(
              opacity: (1 - _dx / width).clamp(0.0, 1.0),
              child: Transform.translate(offset: Offset(_dx, 0), child: Material(type: MaterialType.transparency, child: widget.child)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Переход между экранами часов: новый экран выезжает справа.
class WearRoute<T> extends PageRouteBuilder<T> {
  WearRoute(WidgetBuilder builder)
      : super(
          opaque: true,
          transitionDuration: const Duration(milliseconds: 220),
          reverseTransitionDuration: const Duration(milliseconds: 180),
          pageBuilder: (context, _, __) => builder(context),
          transitionsBuilder: (context, animation, _, child) => SlideTransition(
            position: Tween(begin: const Offset(1, 0), end: Offset.zero)
                .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
            child: child,
          ),
        );
}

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
