import 'dart:convert';
import 'dart:io';

import 'package:budget_app/features/update/data/github_releases.dart';
import 'package:budget_app/features/update/data/update_installer.dart';
import 'package:budget_app/features/update/data/update_installer_io.dart';
import 'package:budget_app/features/update/domain/app_update.dart';
import 'package:budget_app/features/update/presentation/update_cubit.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _android = UpdateConfig(repo: 'owner/budget', currentBuild: 18, platform: TargetPlatform.android);
const _ios = UpdateConfig(repo: 'owner/budget', currentBuild: 18, platform: TargetPlatform.iOS);

final _apk = utf8.encode('new apk bytes');

/// Ответ GitHub `releases/latest` в том виде, в каком его публикует build-apps.yml.
Map<String, dynamic> _release({int build = 19, List<int>? apk, String? digest}) {
  final bytes = apk ?? _apk;
  return {
    'tag_name': 'v3.2.0-build.$build',
    'html_url': 'https://github.com/owner/budget/releases/tag/v3.2.0-build.$build',
    'assets': [
      for (final name in ['budget-app-android.apk', 'budget-app-ios-unsigned.ipa', 'budget-app-windows-setup.exe'])
        {
          'name': name,
          'size': bytes.length,
          'digest': digest ?? 'sha256:${sha256.convert(bytes)}',
          'browser_download_url': 'https://github.com/owner/budget/releases/download/v3.2.0-build.$build/$name',
        },
    ],
  };
}

MockClient _github(Map<String, dynamic> release, {List<int>? download}) => MockClient((request) async {
      if (request.url.host == 'api.github.com') {
        expect(request.url.path, '/repos/owner/budget/releases/latest');
        return http.Response(jsonEncode(release), 200);
      }
      return http.Response.bytes(download ?? _apk, 200);
    });

class FakeInstaller implements UpdateInstaller {
  InstallResult result = InstallResult.systemInstaller;
  UpdateError? downloadError;
  final installed = <String>[];
  var storeInstall = false;
  var downloads = 0;
  var cleanups = 0;

  @override
  Future<String> download(AppUpdate update, http.Client client, void Function(double? progress) onProgress) async {
    downloads++;
    onProgress(0.5);
    onProgress(1);
    if (downloadError != null) throw UpdateException(downloadError!);
    return '/tmp/${update.assetName}';
  }

  @override
  Future<InstallResult> install(String path) async {
    installed.add(path);
    return result;
  }

  @override
  Future<bool> isStoreInstall() async => storeInstall;

  @override
  Future<void> cleanup() async => cleanups++;
}

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  group('release', () {
    test('is parsed from the CI tag and the platform asset', () {
      final update = AppUpdate.fromGitHubRelease(_release(), 'budget-app-android.apk')!;
      expect(update.version, '3.2.0');
      expect(update.build, 19);
      expect(update.label, '3.2.0 (19)');
      expect(update.size, _apk.length);
      expect(update.sha256, sha256.convert(_apk).toString());
      expect(update.downloadUrl.path, endsWith('/budget-app-android.apk'));
    });

    test('without an asset for this platform or with a foreign tag is ignored', () {
      expect(AppUpdate.fromGitHubRelease(_release(), 'budget-app-linux-x64.flatpak'), isNull);
      expect(AppUpdate.fromGitHubRelease({..._release(), 'tag_name': 'nightly'}, 'budget-app-android.apk'), isNull);
    });

    test('only a newer build counts as an update', () async {
      expect((await fetchNewerRelease(_github(_release(build: 19)), _android))?.build, 19);
      expect(await fetchNewerRelease(_github(_release(build: 18)), _android), isNull);
      expect(await fetchNewerRelease(MockClient((_) async => http.Response('', 404)), _android), isNull);
      expect(
        () => fetchNewerRelease(MockClient((_) => throw http.ClientException('offline')), _android),
        throwsA(isA<UpdateException>().having((e) => e.error, 'error', UpdateError.network)),
      );
    });

    test('updates are off in local builds and on the web', () {
      expect(const UpdateConfig(repo: '', currentBuild: 0, platform: TargetPlatform.android).enabled, isFalse);
      expect(
          const UpdateConfig(repo: 'owner/budget', currentBuild: 0, platform: TargetPlatform.windows).enabled, isFalse);
      expect(const UpdateConfig(repo: 'owner/budget', currentBuild: 5, platform: null).enabled, isFalse);
      expect(_android.enabled, isTrue);
    });
  });

  group('UpdateCubit', () {
    test('finds an update, downloads it and hands it to the installer', () async {
      final installer = FakeInstaller();
      final cubit = UpdateCubit(prefs, config: _android, client: _github(_release()), installer: installer);
      final states = <UpdateStatus>[];
      cubit.stream.listen((s) => states.add(s.status));

      await cubit.check();
      expect(cubit.state.status, UpdateStatus.available);
      expect(cubit.shouldPrompt, isTrue);

      await cubit.startUpdate();
      expect(cubit.state.status, UpdateStatus.ready);
      expect(cubit.state.installResult, InstallResult.systemInstaller);
      expect(installer.installed, ['/tmp/budget-app-android.apk']);
      expect(states, containsAllInOrder([UpdateStatus.checking, UpdateStatus.available, UpdateStatus.downloading]));

      // «Установить» ещё раз (пользователь закрыл установщик) — без повторной загрузки.
      await cubit.startUpdate();
      expect(installer.downloads, 1);
      expect(installer.installed, hasLength(2));
    });

    test('"Later" stops the prompt for this version only', () async {
      final cubit =
          UpdateCubit(prefs, config: _android, client: _github(_release(build: 19)), installer: FakeInstaller());
      await cubit.check();
      await cubit.dismiss();
      expect(cubit.shouldPrompt, isFalse);
      expect(cubit.state.status, UpdateStatus.available); // в настройках обновление видно

      final next =
          UpdateCubit(prefs, config: _android, client: _github(_release(build: 20)), installer: FakeInstaller());
      await next.check();
      expect(next.shouldPrompt, isTrue);
    });

    test('no update cleans up old downloads', () async {
      final installer = FakeInstaller();
      final cubit = UpdateCubit(prefs, config: _android, client: _github(_release(build: 18)), installer: installer);
      await cubit.check();
      expect(cubit.state.status, UpdateStatus.upToDate);
      expect(installer.cleanups, 1);
    });

    test('a damaged download is reported and can be retried', () async {
      final installer = FakeInstaller()..downloadError = UpdateError.corrupted;
      final cubit = UpdateCubit(prefs, config: _android, client: _github(_release()), installer: installer);
      await cubit.check();
      await cubit.startUpdate();
      expect(cubit.state.status, UpdateStatus.failed);
      expect(cubit.state.error, UpdateError.corrupted);
      expect(cubit.state.update?.build, 19, reason: 'retry needs the update');

      installer.downloadError = null;
      await cubit.startUpdate();
      expect(cubit.state.status, UpdateStatus.ready);
    });

    test('automatic check is silent offline and runs at most every 12 hours', () async {
      var now = DateTime(2026, 12, 6, 9);
      var requests = 0;
      var offline = true;
      final client = MockClient((request) async {
        requests++;
        if (offline) throw http.ClientException('offline');
        return http.Response(jsonEncode(_release(build: 18)), 200);
      });
      final cubit = UpdateCubit(prefs, config: _android, client: client, installer: FakeInstaller(), now: () => now);

      await cubit.autoCheck();
      expect(cubit.state.status, UpdateStatus.idle, reason: 'no error without asking');

      offline = false;
      await cubit.autoCheck();
      expect(cubit.state.status, UpdateStatus.upToDate);
      now = now.add(const Duration(hours: 2));
      await cubit.autoCheck();
      expect(requests, 2);

      now = now.add(const Duration(hours: 11));
      await cubit.autoCheck();
      expect(requests, 3);
    });

    test('installed from a store: no requests, nothing to show', () async {
      var requests = 0;
      final client = MockClient((_) async {
        requests++;
        return http.Response(jsonEncode(_release()), 200);
      });
      final cubit =
          UpdateCubit(prefs, config: _android, client: client, installer: FakeInstaller()..storeInstall = true);

      await cubit.autoCheck();
      expect(cubit.state.status, UpdateStatus.managedByStore);
      await cubit.check();
      expect(cubit.state.status, UpdateStatus.managedByStore);
      expect(cubit.shouldPrompt, isFalse);
      expect(requests, 0);
    });

    test('Android stores are told apart from installing the APK by hand', () {
      for (final store in ['com.android.vending', 'ru.vk.store', 'org.fdroid.fdroid', 'com.huawei.appmarket']) {
        expect(androidStoreInstallers, contains(store));
      }
      for (final manual in [null, 'com.google.android.packageinstaller', 'com.android.packageinstaller']) {
        expect(androidStoreInstallers.contains(manual), isFalse);
      }
    });

    test('on iPhone the release page opens instead of installing', () async {
      final opened = <Uri>[];
      final installer = FakeInstaller();
      final cubit =
          UpdateCubit(prefs, config: _ios, client: _github(_release()), installer: installer, openUrl: (url) async {
        opened.add(url);
        return true;
      });
      await cubit.check();
      await cubit.startUpdate();
      expect(opened.single.path, '/owner/budget/releases/tag/v3.2.0-build.19');
      expect(installer.downloads, 0);
    });
  });

  group('download', () {
    late Directory dir;
    setUp(() async => dir = await Directory.systemTemp.createTemp('budget-update-test'));
    tearDown(() async => dir.delete(recursive: true));

    test('keeps a file whose SHA-256 matches the release', () async {
      final update = AppUpdate.fromGitHubRelease(_release(), 'budget-app-android.apk')!;
      final progress = <double?>[];
      final path = await PlatformUpdateInstaller(downloadDir: () async => dir)
          .download(update, _github(_release()), progress.add);
      expect(await File(path).readAsBytes(), _apk);
      expect(progress.last, 1.0);
    });

    test('rejects a file that differs from the release', () async {
      final update = AppUpdate.fromGitHubRelease(_release(), 'budget-app-android.apk')!;
      final tampered = utf8.encode('tampered apk!');
      expect(tampered.length, _apk.length);
      await expectLater(
        PlatformUpdateInstaller(downloadDir: () async => dir)
            .download(update, _github(_release(), download: tampered), (_) {}),
        throwsA(isA<UpdateException>().having((e) => e.error, 'error', UpdateError.corrupted)),
      );
      expect(dir.listSync(recursive: true), isEmpty, reason: 'nothing is left to install');
    });
  });
}
