import 'package:http/http.dart' as http;

import '../domain/app_update.dart';
import 'update_installer.dart';

/// Веб: обновлять нечего — сайт всегда отдаёт последнюю версию.
class PlatformUpdateInstaller implements UpdateInstaller {
  @override
  Future<String> download(AppUpdate update, http.Client client, void Function(double? progress) onProgress) =>
      throw UnsupportedError('In-app updates are not available on the web');

  @override
  Future<InstallResult> install(String path) => throw UnsupportedError('In-app updates are not available on the web');

  @override
  Future<bool> isStoreInstall() async => false;

  @override
  Future<void> cleanup() async {}
}
