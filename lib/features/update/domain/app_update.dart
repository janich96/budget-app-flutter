import 'package:flutter/foundation.dart';

/// Откуда приложение узнаёт о новых версиях: релизы GitHub, куда CI выкладывает сборки.
///
/// Обе настройки передаёт только CI (.github/workflows/build-apps.yml):
///   --dart-define=UPDATE_REPO=owner/repo --dart-define=RELEASE_BUILD=<номер сборки>
/// В локальных сборках их нет, и обновление отключено. Так же должно быть в сборках
/// для магазинов: магазины обновляют приложения сами и не разрешают делать это в обход.
class UpdateConfig {
  /// Репозиторий GitHub, `owner/repo`.
  final String repo;

  /// Номер сборки CI, которая сейчас запущена.
  final int currentBuild;

  /// null — веб: веб-версия всегда свежая.
  final TargetPlatform? platform;

  const UpdateConfig({required this.repo, required this.currentBuild, required this.platform});

  factory UpdateConfig.fromEnvironment() => UpdateConfig(
        repo: const String.fromEnvironment('UPDATE_REPO'),
        currentBuild: const int.fromEnvironment('RELEASE_BUILD'),
        platform: kIsWeb ? null : defaultTargetPlatform,
      );

  /// Файл релиза для этой платформы (имена задаёт build-apps.yml).
  String? get assetName => switch (platform) {
        TargetPlatform.android => 'budget-app-android.apk',
        TargetPlatform.windows => 'budget-app-windows-setup.exe',
        TargetPlatform.macOS => 'budget-app-macos.dmg',
        TargetPlatform.linux => 'budget-app-linux-x64.flatpak',
        TargetPlatform.iOS => 'budget-app-ios-unsigned.ipa',
        _ => null,
      };

  bool get enabled => repo.contains('/') && currentBuild > 0 && assetName != null;

  /// Неподписанную сборку для iPhone нельзя установить из приложения: её переподписывают
  /// при установке (AltStore, Sideloadly). Там приложение только сообщает о новой версии.
  bool get installsInApp => platform != TargetPlatform.iOS;
}

/// Магазины и менеджеры обновлений на Android, которые сами обновляют установленное
/// ими приложение (по имени установщика пакета). Системный установщик
/// (`com.android.packageinstaller`, `com.google.android.packageinstaller` и т. п.) и adb (null) —
/// это установка APK вручную: тогда обновляет само приложение.
const androidStoreInstallers = {
  'com.android.vending', // Google Play
  'com.google.android.feedback', // Google Play (старые версии)
  'com.aurora.store', // Aurora Store (клиент Google Play)
  'ru.vk.store', // RuStore
  'com.sec.android.app.samsungapps', // Galaxy Store
  'com.huawei.appmarket', // AppGallery
  'com.xiaomi.market', // Xiaomi GetApps
  'com.xiaomi.mipicks', // Xiaomi GetApps
  'com.heytap.market', // OPPO, realme, OnePlus App Market
  'com.oppo.market',
  'com.bbk.appstore', // vivo App Store
  'com.amazon.venezia', // Amazon Appstore
  'org.fdroid.fdroid', // F-Droid (и репозитории вроде IzzyOnDroid)
  'org.fdroid.basic',
  'com.looker.droidify', // Droid-ify
  'com.machiav3lli.fdroid', // Neo Store
  'dev.imranr.obtainium', // Obtainium — сам следит за релизами GitHub
  'dev.imranr.obtainium.fdroid',
};

/// Новая версия из релиза GitHub.
class AppUpdate {
  /// Версия из pubspec.yaml, например `3.2.0`.
  final String version;

  /// Номер сборки CI — по нему версии и сравниваются.
  final int build;

  /// Страница релиза.
  final Uri pageUrl;

  final String assetName;
  final Uri downloadUrl;

  /// Размер файла в байтах; 0 — неизвестен.
  final int size;

  /// SHA-256 файла (hex), если GitHub его сообщил.
  final String? sha256;

  const AppUpdate({
    required this.version,
    required this.build,
    required this.pageUrl,
    required this.assetName,
    required this.downloadUrl,
    this.size = 0,
    this.sha256,
  });

  /// «3.2.0 (42)» — как версия в настройках.
  String get label => '$version ($build)';

  static final _tag = RegExp(r'^v?(\d+(?:\.\d+)*)-build\.(\d+)$');

  /// Разбирает ответ `GET /repos/{repo}/releases/latest`. null — в релизе нет файла
  /// для этой платформы или тег не в формате CI (`v3.2.0-build.42`).
  static AppUpdate? fromGitHubRelease(Map<String, dynamic> json, String assetName) {
    final match = _tag.firstMatch(json['tag_name'] as String? ?? '');
    final page = Uri.tryParse(json['html_url'] as String? ?? '');
    if (match == null || page == null) return null;

    final assets = (json['assets'] as List? ?? const []).whereType<Map>();
    final asset = assets.where((a) => a['name'] == assetName).firstOrNull;
    final url = Uri.tryParse(asset?['browser_download_url'] as String? ?? '');
    if (asset == null || url == null) return null;

    final digest = asset['digest'] as String?;
    return AppUpdate(
      version: match.group(1)!,
      build: int.parse(match.group(2)!),
      pageUrl: page,
      assetName: assetName,
      downloadUrl: url,
      size: (asset['size'] as num?)?.toInt() ?? 0,
      sha256: digest != null && digest.startsWith('sha256:') ? digest.substring(7).toLowerCase() : null,
    );
  }
}

enum UpdateError {
  /// Нет сети или GitHub недоступен.
  network,

  /// Скачанный файл не совпал по размеру или контрольной сумме.
  corrupted,

  /// Не удалось запустить установку.
  installFailed,
}

class UpdateException implements Exception {
  final UpdateError error;
  final Object? cause;
  const UpdateException(this.error, [this.cause]);

  @override
  String toString() => 'UpdateException($error${cause == null ? '' : ': $cause'})';
}

/// Что произошло после запуска установки.
enum InstallResult {
  /// Установщик запущен, приложение сейчас закроется и откроется уже новым (Windows, macOS).
  restarting,

  /// Открылся системный установщик: пользователь подтверждает установку (Android).
  systemInstaller,

  /// Пакет открыт в «Центре приложений»: там нажимают «Установить» (Linux).
  softwareCenter,

  /// Открыт образ диска: новую версию перетаскивают в «Программы» (macOS, когда
  /// приложение не может заменить себя само, например запущено не из «Программ»).
  diskImage,
}
