import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/app_update.dart';
import 'update_installer.dart';

/// Установка обновлений на Android, Windows, macOS и Linux.
///
/// * Android — системный установщик (android/app/src/phone/.../AppUpdateInstaller.kt).
/// * Windows — установщик Inno Setup в тихом режиме; после установки он сам
///   запускает приложение (windows/installer/budget_tracker.iss, параметр /relaunch=1).
/// * macOS — скрипт ждёт закрытия приложения, заменяет его версией из образа диска
///   и запускает снова. Если заменить нельзя (нет прав, запуск из «Загрузок»
///   или с образа) — просто открывает образ, как при первой установке.
/// * Linux (flatpak) — пакет открывается в «Центре приложений» (через портал
///   рабочего стола): переустановить себя из песочницы приложение не может.
class PlatformUpdateInstaller implements UpdateInstaller {
  static const _channel = MethodChannel('budget/updater');

  /// Папка для загрузок; в тестах — временная.
  final Future<Directory> Function() _downloadDir;

  PlatformUpdateInstaller({Future<Directory> Function()? downloadDir})
      : _downloadDir = downloadDir ?? _defaultDownloadDir;

  /// Пауза перед выходом: интерфейс успевает показать «Перезапуск…».
  static const _exitDelay = Duration(milliseconds: 600);

  @override
  Future<String> download(AppUpdate update, http.Client client, void Function(double? progress) onProgress) async {
    final dir = await _downloadDir();
    await dir.create(recursive: true);
    final target = File('${dir.path}${Platform.pathSeparator}${update.assetName}');
    final partial = File('${target.path}.part');

    final digest = _DigestSink();
    final hasher = sha256.startChunkedConversion(digest);
    var received = 0;
    try {
      final response = await client.send(http.Request('GET', update.downloadUrl));
      if (response.statusCode != 200) throw UpdateException(UpdateError.network, 'HTTP ${response.statusCode}');
      final total = response.contentLength ?? update.size;
      final sink = partial.openWrite();
      try {
        await for (final chunk in response.stream.timeout(const Duration(seconds: 60))) {
          sink.add(chunk);
          hasher.add(chunk);
          received += chunk.length;
          onProgress(total > 0 ? (received / total).clamp(0.0, 1.0) : null);
        }
      } finally {
        await sink.close();
      }
      hasher.close();
    } on UpdateException {
      rethrow;
    } catch (e) {
      throw UpdateException(UpdateError.network, e);
    }

    final sizeOk = update.size <= 0 || received == update.size;
    final hashOk = update.sha256 == null || digest.value.toString() == update.sha256;
    if (!sizeOk || !hashOk) {
      await partial.delete().catchError((_) => partial);
      throw const UpdateException(UpdateError.corrupted);
    }
    if (await target.exists()) await target.delete();
    await partial.rename(target.path);
    return target.path;
  }

  @override
  Future<InstallResult> install(String path) async {
    try {
      if (Platform.isAndroid) {
        await _channel.invokeMethod<void>('installApk', {'path': path});
        return InstallResult.systemInstaller;
      }
      if (Platform.isWindows) return await _installWindows(path);
      if (Platform.isMacOS) return await _installMacOS(path);
      if (Platform.isLinux) {
        if (!await launchUrl(Uri.file(path))) throw const UpdateException(UpdateError.installFailed);
        return InstallResult.softwareCenter;
      }
    } on UpdateException {
      rethrow;
    } catch (e) {
      throw UpdateException(UpdateError.installFailed, e);
    }
    throw UpdateException(UpdateError.installFailed, 'Unsupported platform ${Platform.operatingSystem}');
  }

  Future<InstallResult> _installWindows(String setup) async {
    // Установщик ставит приложение для текущего пользователя или для всех (в Program Files,
    // с правами администратора). Обновляем тем же способом, иначе получатся две копии.
    final exe = Platform.resolvedExecutable.toLowerCase();
    final allUsers = [Platform.environment['ProgramFiles'], Platform.environment['ProgramW6432']]
        .whereType<String>()
        .any((dir) => exe.startsWith(dir.toLowerCase()));
    await Process.start(
      setup,
      [
        '/SILENT', // окно с ходом установки, без вопросов
        '/SP-',
        '/SUPPRESSMSGBOXES',
        '/NOCANCEL',
        '/NORESTART',
        '/CLOSEAPPLICATIONS',
        '/relaunch=1',
        allUsers ? '/ALLUSERS' : '/CURRENTUSER',
      ],
      mode: ProcessStartMode.detached,
    );
    _exitSoon();
    return InstallResult.restarting;
  }

  Future<InstallResult> _installMacOS(String dmg) async {
    // …/Budget Tracker.app/Contents/MacOS/Budget Tracker → …/Budget Tracker.app
    final bundle = File(Platform.resolvedExecutable).parent.parent.parent.path;
    final replaceable = bundle.endsWith('.app') &&
        !bundle.contains('/AppTranslocation/') &&
        !bundle.startsWith('/Volumes/') &&
        await _canWrite(Directory(bundle).parent);
    if (!replaceable) {
      await Process.run('open', [dmg]);
      return InstallResult.diskImage;
    }
    final script = File('${(await _downloadDir()).path}/install-update.sh');
    await script.writeAsString(_macInstallScript);
    await Process.start('/bin/sh', [script.path, '$pid', dmg, bundle], mode: ProcessStartMode.detached);
    _exitSoon();
    return InstallResult.restarting;
  }

  @override
  Future<bool> isStoreInstall() async {
    try {
      if (Platform.isAndroid) {
        return androidStoreInstallers.contains(await _channel.invokeMethod<String>('installerPackage'));
      }
      if (Platform.isIOS) return await _channel.invokeMethod<bool>('hasStoreReceipt') ?? false;
      if (Platform.isMacOS) {
        // У приложений из Mac App Store в пакете лежит чек магазина.
        final bundle = File(Platform.resolvedExecutable).parent.parent.parent.path;
        return await File('$bundle/Contents/_MASReceipt/receipt').exists();
      }
      if (Platform.isWindows) {
        // Приложения из Microsoft Store (MSIX) работают из C:\Program Files\WindowsApps.
        return Platform.resolvedExecutable.toLowerCase().contains(r'\windowsapps\');
      }
      if (Platform.isLinux) {
        // Snap Store обновляет пакеты сам. Сборки для Flathub собираются там же, без флагов
        // обновления (UpdateConfig), так что их отдельно распознавать не нужно.
        return Platform.environment.containsKey('SNAP_NAME');
      }
    } catch (_) {
      // Не смогли определить — считаем установкой вручную.
    }
    return false;
  }

  @override
  Future<void> cleanup() async {
    try {
      final dir = await _downloadDir();
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (_) {
      // Файл ещё открыт установщиком — удалим в следующий раз.
    }
  }

  /// Android: cacheDir/budget-update (его отдаёт установщику FileProvider, см. update_paths.xml).
  /// Linux: в flatpak у приложения свой /tmp, недоступный «Центру приложений», поэтому кэш
  /// (`~/.var/app/<id>/cache`). Остальные — временная папка системы.
  static Future<Directory> _defaultDownloadDir() async {
    final base = Platform.isLinux ? await getApplicationCacheDirectory() : await getTemporaryDirectory();
    return Directory('${base.path}${Platform.pathSeparator}budget-update');
  }

  static Future<bool> _canWrite(Directory dir) async {
    final probe = File('${dir.path}/.budget-update-$pid');
    try {
      await probe.writeAsString('');
      await probe.delete();
      return true;
    } catch (_) {
      return false;
    }
  }

  static void _exitSoon() => Timer(_exitDelay, () => exit(0));
}

class _DigestSink implements Sink<Digest> {
  Digest? _value;
  Digest get value => _value!;

  @override
  void add(Digest data) => _value = data;

  @override
  void close() {}
}

/// Аргументы: PID приложения, путь к .dmg, путь к установленному .app.
const _macInstallScript = r'''#!/bin/sh
PID="$1"; DMG="$2"; APP="$3"
# Ждём, пока приложение закроется.
while kill -0 "$PID" 2>/dev/null; do sleep 0.2; done
MNT="$(mktemp -d)"
if hdiutil attach -nobrowse -readonly -noautoopen -mountpoint "$MNT" "$DMG" >/dev/null; then
  SRC=""
  for f in "$MNT"/*.app; do SRC="$f"; break; done
  if [ -d "$SRC" ] && ditto "$SRC" "$APP.new"; then
    xattr -dr com.apple.quarantine "$APP.new" 2>/dev/null
    rm -rf "$APP.old"
    # Подменяем атомарно; если не вышло — возвращаем старую версию.
    if mv "$APP" "$APP.old"; then
      if mv "$APP.new" "$APP"; then rm -rf "$APP.old"; else mv "$APP.old" "$APP"; fi
    fi
  fi
  rm -rf "$APP.new"
  hdiutil detach "$MNT" -quiet || hdiutil detach "$MNT" -force -quiet
fi
rmdir "$MNT" 2>/dev/null
rm -f "$DMG"
open "$APP"
''';
