import 'package:flutter/widgets.dart';

import 'wear/wear_app.dart';
import 'wear/wear_bridge.dart';
import 'wear/wear_store.dart';
import 'wear/widgets/wear_page.dart';

/// Точка входа приложения для часов Wear OS:
///   flutter run --flavor wear -t lib/main_wear.dart
///   flutter build apk --flavor wear -t lib/main_wear.dart
///
/// Firebase здесь не используется: часы получают данные с телефона
/// и отправляют ему траты (lib/features/watch).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  RotaryInput.initialize();

  final bridge = WearBridge();
  final store = WearStore(bridge);
  final isRound = await bridge.isRound();
  // Первый экран не ждёт данных: пока они читаются, на нём индикатор загрузки.
  store.refresh();

  runApp(WearApp(store: store, isRound: isRound));
}
