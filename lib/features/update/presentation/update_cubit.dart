import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/github_releases.dart';
import '../data/update_installer.dart';
import '../domain/app_update.dart';

enum UpdateStatus {
  idle,

  /// Приложение установлено из магазина, и обновляет его магазин: ничего не проверяем
  /// и не показываем.
  managedByStore,
  checking,

  /// Проверили — установлена последняя версия.
  upToDate,
  available,
  downloading,

  /// Файл скачан и передан установщику; ждём действия пользователя (Android, Linux,
  /// образ диска на macOS). Кнопка «Установить» запускает установщик снова.
  ready,

  /// Установщик запущен, приложение закрывается (Windows, macOS).
  restarting,
  failed,
}

class UpdateState extends Equatable {
  final UpdateStatus status;
  final AppUpdate? update;

  /// Доля скачанного, 0..1; null — неизвестна.
  final double? progress;
  final InstallResult? installResult;
  final UpdateError? error;

  const UpdateState({
    this.status = UpdateStatus.idle,
    this.update,
    this.progress,
    this.installResult,
    this.error,
  });

  UpdateState copyWith({
    required UpdateStatus status,
    AppUpdate? update,
    double? progress,
    InstallResult? installResult,
    UpdateError? error,
  }) =>
      UpdateState(
        status: status,
        update: update ?? this.update,
        progress: progress,
        installResult: installResult,
        error: error,
      );

  @override
  List<Object?> get props => [status, update?.build, progress, installResult, error];
}

/// Обновление приложения, скачанного не из магазина: проверка релизов GitHub,
/// загрузка и установка (см. [UpdateConfig] и [UpdateInstaller]).
class UpdateCubit extends Cubit<UpdateState> {
  static const _dismissedKey = 'update_dismissed_build';
  static const _checkedAtKey = 'update_checked_at';

  /// Как часто проверять сами, без просьбы пользователя.
  static const autoCheckInterval = Duration(hours: 12);

  final UpdateConfig config;
  final SharedPreferences _prefs;
  final http.Client _http;
  final UpdateInstaller _installer;
  final Future<bool> Function(Uri url) _openUrl;
  final DateTime Function() _now;

  String? _downloadedPath;
  bool? _storeInstall;

  UpdateCubit(
    this._prefs, {
    UpdateConfig? config,
    http.Client? client,
    UpdateInstaller? installer,
    Future<bool> Function(Uri url)? openUrl,
    DateTime Function()? now,
  })  : config = config ?? UpdateConfig.fromEnvironment(),
        _http = client ?? http.Client(),
        _installer = installer ?? UpdateInstaller(),
        _openUrl = openUrl ?? ((url) => launchUrl(url, mode: LaunchMode.externalApplication)),
        _now = now ?? DateTime.now,
        super(const UpdateState());

  bool get enabled => config.enabled;

  /// Предложить обновиться при запуске: новая версия есть, и от неё не отказывались.
  bool get shouldPrompt =>
      state.status == UpdateStatus.available && state.update?.build != _prefs.getInt(_dismissedKey);

  /// Проверка при запуске и при возвращении в приложение — не чаще [autoCheckInterval].
  Future<void> autoCheck() async {
    if (!enabled || state.status != UpdateStatus.idle && state.status != UpdateStatus.upToDate) return;
    if (await _isManagedByStore()) return;
    final last = DateTime.fromMillisecondsSinceEpoch(_prefs.getInt(_checkedAtKey) ?? 0);
    if (_now().difference(last) < autoCheckInterval) return;
    await check(manual: false);
  }

  /// [manual] — пользователь нажал «Проверить обновления»: ошибку показываем.
  /// Автоматическая проверка без сети просто молчит.
  Future<void> check({bool manual = true}) async {
    if (!enabled ||
        state.status == UpdateStatus.checking ||
        state.status == UpdateStatus.downloading ||
        state.status == UpdateStatus.managedByStore) {
      return;
    }
    if (await _isManagedByStore()) return;
    emit(const UpdateState(status: UpdateStatus.checking));
    try {
      final update = await fetchNewerRelease(_http, config);
      await _prefs.setInt(_checkedAtKey, _now().millisecondsSinceEpoch);
      if (update == null) {
        await _installer.cleanup();
        emit(const UpdateState(status: UpdateStatus.upToDate));
      } else {
        emit(UpdateState(status: UpdateStatus.available, update: update));
      }
    } on UpdateException catch (e) {
      emit(manual ? UpdateState(status: UpdateStatus.failed, error: e.error) : const UpdateState());
    }
  }

  /// Один раз узнаёт у системы, откуда установлено приложение. Если из магазина —
  /// переходит в [UpdateStatus.managedByStore] навсегда (до перезапуска).
  Future<bool> _isManagedByStore() async {
    final fromStore = _storeInstall ??= await _installer.isStoreInstall();
    if (fromStore && state.status != UpdateStatus.managedByStore) {
      emit(const UpdateState(status: UpdateStatus.managedByStore));
    }
    return fromStore;
  }

  /// «Позже»: при запуске больше не предлагать эту версию (в настройках она видна).
  Future<void> dismiss() async {
    final build = state.update?.build;
    if (build != null) await _prefs.setInt(_dismissedKey, build);
  }

  /// «Обновить»: скачать и установить. На iPhone — открыть страницу релиза.
  Future<void> startUpdate() async {
    final update = state.update;
    if (update == null || state.status == UpdateStatus.downloading || state.status == UpdateStatus.restarting) return;

    if (!config.installsInApp) {
      await _openUrl(update.pageUrl);
      return;
    }

    final path = _downloadedPath;
    if (path != null) return _install(update, path);

    emit(state.copyWith(status: UpdateStatus.downloading, progress: 0));
    try {
      var lastPercent = 0;
      final downloaded = await _installer.download(update, _http, (progress) {
        // Не чаще раза в процент — иначе тысячи перерисовок.
        final percent = ((progress ?? 0) * 100).floor();
        if (progress != null && percent == lastPercent) return;
        lastPercent = percent;
        emit(state.copyWith(status: UpdateStatus.downloading, progress: progress));
      });
      _downloadedPath = downloaded;
      await _install(update, downloaded);
    } on UpdateException catch (e) {
      emit(state.copyWith(status: UpdateStatus.failed, error: e.error));
    }
  }

  Future<void> _install(AppUpdate update, String path) async {
    try {
      final result = await _installer.install(path);
      emit(state.copyWith(
        status: result == InstallResult.restarting ? UpdateStatus.restarting : UpdateStatus.ready,
        installResult: result,
      ));
    } on UpdateException catch (e) {
      emit(state.copyWith(status: UpdateStatus.failed, error: e.error));
    }
  }

  /// Открыть страницу релиза — запасной путь, если установка не удалась.
  Future<void> openReleasePage() async {
    final update = state.update;
    if (update != null) await _openUrl(update.pageUrl);
  }
}
