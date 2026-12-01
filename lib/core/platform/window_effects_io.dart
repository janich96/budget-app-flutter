import 'dart:io';

import 'package:flutter_acrylic/flutter_acrylic.dart';

/// Mica появилась в Windows 11 (сборка 22000). На Windows 10 окно остаётся обычным.
bool get _supportsMica {
  final match = RegExp(r'Build (\d+)').firstMatch(Platform.operatingSystemVersion);
  final build = match == null ? 0 : int.tryParse(match.group(1)!) ?? 0;
  return build >= 22000;
}

/// Включает материал окна; возвращает true, если он включён.
Future<bool> initialize() async {
  try {
    if (Platform.isWindows) {
      if (!_supportsMica) return false;
      await Window.initialize();
      await Window.setEffect(effect: WindowEffect.mica, dark: false);
      return true;
    }
    if (Platform.isMacOS) {
      await Window.initialize();
      await Window.setEffect(effect: WindowEffect.sidebar);
      return true;
    }
  } catch (_) {
    // Эффект не поддерживается — остаётся обычное непрозрачное окно.
  }
  return false;
}

Future<void> setDark(bool dark) async {
  try {
    if (Platform.isWindows) {
      await Window.setEffect(effect: WindowEffect.mica, dark: dark);
    } else if (Platform.isMacOS) {
      await Window.overrideMacOSBrightness(dark: dark);
    }
  } catch (_) {}
}
