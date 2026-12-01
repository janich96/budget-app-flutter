import 'package:material_ui/material_ui.dart';

import 'window_effects_stub.dart' if (dart.library.io) 'window_effects_io.dart' as impl;

/// Системные материалы окна: Mica на Windows 11 и полупрозрачная боковая панель на macOS.
///
/// Пока эффект включён ([translucent]), каркас приложения оставляет фон боковой
/// панели прозрачным, и сквозь неё видно материал окна. На других системах,
/// в браузере и на Windows 10 ничего не меняется.
abstract final class WindowEffects {
  static final translucent = ValueNotifier<bool>(false);

  static Future<void> initialize() async {
    translucent.value = await impl.initialize();
  }

  /// Светлый или тёмный вариант материала — по теме приложения, а не системы.
  static Future<void> setDark(bool dark) async {
    if (translucent.value) await impl.setDark(dark);
  }
}

/// Держит материал окна в той же яркости, что и тема приложения.
class WindowEffectsSync extends StatefulWidget {
  final Widget child;
  const WindowEffectsSync({super.key, required this.child});

  @override
  State<WindowEffectsSync> createState() => _WindowEffectsSyncState();
}

class _WindowEffectsSyncState extends State<WindowEffectsSync> {
  Brightness? _applied;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final brightness = Theme.of(context).brightness;
    if (brightness != _applied) {
      _applied = brightness;
      WindowEffects.setDark(brightness == Brightness.dark);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
