import 'package:http/http.dart' as http;

import '../domain/app_update.dart';
import 'update_installer_stub.dart' if (dart.library.io) 'update_installer_io.dart' as platform;

/// Скачивает и устанавливает обновление способом, принятым на платформе.
abstract class UpdateInstaller {
  factory UpdateInstaller() = platform.PlatformUpdateInstaller;

  /// Скачивает файл обновления, проверяет размер и SHA-256 и возвращает путь к нему.
  /// [onProgress] получает долю от 0 до 1 (null — размер неизвестен).
  Future<String> download(AppUpdate update, http.Client client, void Function(double? progress) onProgress);

  /// Запускает установку скачанного файла.
  Future<InstallResult> install(String path);

  /// Приложение установлено из магазина, который обновляет его сам (Google Play, RuStore,
  /// App Store, Microsoft Store…): тогда о новых версиях не сообщаем.
  Future<bool> isStoreInstall();

  /// Удаляет скачанные ранее файлы обновлений.
  Future<void> cleanup();
}
