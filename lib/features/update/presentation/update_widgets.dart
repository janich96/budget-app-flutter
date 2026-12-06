import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/presentation/widgets/app_dialog.dart';
import '../../../core/router/app_router.dart';
import '../../onboarding/tutorial/tutorial_controller.dart';
import '../domain/app_update.dart';
import 'update_cubit.dart';

/// Проверяет обновления при запуске и при возвращении в приложение и, если вышла
/// новая версия, предлагает обновиться — когда пользователь ничем не занят:
/// не во время обучения и не поверх другого диалога.
class UpdatePrompt extends StatefulWidget {
  final Widget child;
  const UpdatePrompt({super.key, required this.child});

  @override
  State<UpdatePrompt> createState() => _UpdatePromptState();
}

class _UpdatePromptState extends State<UpdatePrompt> with WidgetsBindingObserver {
  late final UpdateCubit _cubit = context.read<UpdateCubit>();

  /// За запуск предлагаем не больше одного раза.
  bool _prompted = false;
  bool _waiting = false;

  @override
  void initState() {
    super.initState();
    if (!_cubit.enabled) return;
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _cubit.autoCheck());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopWaiting();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _cubit.autoCheck();
  }

  void _tryPrompt() {
    if (!mounted || _prompted || !_cubit.shouldPrompt) return _stopWaiting();
    final navigator = appRouter.routerDelegate.navigatorKey.currentState;
    if (navigator == null || navigator.canPop() || tutorialController.active) {
      // Открыт диалог, вложенный экран или идёт обучение — подождём.
      if (!_waiting) {
        _waiting = true;
        appRouter.routerDelegate.addListener(_tryPrompt);
        tutorialController.addListener(_tryPrompt);
      }
      return;
    }
    _stopWaiting();
    _prompted = true;
    showUpdateDialog(navigator.context);
  }

  void _stopWaiting() {
    if (!_waiting) return;
    _waiting = false;
    appRouter.routerDelegate.removeListener(_tryPrompt);
    tutorialController.removeListener(_tryPrompt);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UpdateCubit, UpdateState>(
      listenWhen: (previous, current) =>
          current.status == UpdateStatus.available && previous.status != UpdateStatus.available,
      listener: (_, __) => _tryPrompt(),
      child: widget.child,
    );
  }
}

Future<void> showUpdateDialog(BuildContext context) =>
    showAppDialog<void>(context: context, builder: (_) => const UpdateDialog());

/// Диалог обновления: предложение, загрузка с прогрессом, установка или ошибка.
class UpdateDialog extends StatelessWidget {
  const UpdateDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<UpdateCubit>();

    return BlocBuilder<UpdateCubit, UpdateState>(
      builder: (context, state) {
        void close() => Navigator.of(context).pop();
        final version = state.update?.label ?? '';
        Widget? progress;
        final String message;
        final List<DialogAction> actions;

        switch (state.status) {
          case UpdateStatus.downloading:
            message = l10n.downloadingUpdate(((state.progress ?? 0) * 100).round());
            progress = LinearProgressIndicator(value: state.progress);
            // Загрузка продолжится и без диалога — ход виден в настройках.
            actions = [DialogAction.cancel(l10n.updateHide)];
          case UpdateStatus.restarting:
            message = l10n.updateRestarting;
            progress = const LinearProgressIndicator();
            actions = const [];
          case UpdateStatus.ready:
            message = switch (state.installResult) {
              InstallResult.softwareCenter => l10n.updateReadyLinux,
              InstallResult.diskImage => l10n.updateReadyDiskImage,
              _ => l10n.updateReadyAndroid,
            };
            actions = [
              DialogAction.cancel(l10n.updateDone),
              DialogAction(l10n.updateInstall, primary: true, onPressed: cubit.startUpdate),
            ];
          case UpdateStatus.failed:
            message = l10n.updateError(state.error ?? UpdateError.network);
            actions = [
              DialogAction.cancel(MaterialLocalizations.of(context).closeButtonLabel),
              if (state.update != null) DialogAction(l10n.openDownloadPage, onPressed: cubit.openReleasePage),
              DialogAction(
                l10n.updateRetry,
                primary: true,
                onPressed: state.update != null ? cubit.startUpdate : cubit.check,
              ),
            ];
          case UpdateStatus.available when !cubit.config.installsInApp:
            message = '${l10n.updateAvailableMessage(version)}\n\n${l10n.updateIosHint}';
            actions = [
              DialogAction.cancel(l10n.updateLater, onPressed: () {
                cubit.dismiss();
                close();
              }),
              DialogAction(l10n.openDownloadPage, primary: true, onPressed: () {
                cubit.startUpdate();
                close();
              }),
            ];
          case _:
            message = l10n.updateAvailableMessage(version);
            actions = [
              DialogAction.cancel(l10n.updateLater, onPressed: () {
                cubit.dismiss();
                close();
              }),
              DialogAction(l10n.updateNow, primary: true, onPressed: cubit.startUpdate),
            ];
        }

        return AppDialog(
          title: l10n.updateAvailable,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(message),
              if (progress != null) ...[const SizedBox(height: 16), progress],
            ],
          ),
          actions: actions,
        );
      },
    );
  }
}

/// Строка «Проверить обновления» / «Доступна версия …» в настройках, раздел «О приложении».
class UpdateTile extends StatelessWidget {
  const UpdateTile({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<UpdateCubit>();
    if (!cubit.enabled) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return BlocBuilder<UpdateCubit, UpdateState>(
      builder: (context, state) {
        // Обновления приходят из магазина — проверять тут нечего.
        if (state.status == UpdateStatus.managedByStore) return const SizedBox.shrink();
        final update = state.update;
        if (update != null) {
          final downloading = state.status == UpdateStatus.downloading;
          return ListTile(
            leading: Icon(Icons.system_update_alt_rounded, color: theme.colorScheme.primary),
            title: Text(l10n.updateAvailableVersion(update.label)),
            subtitle: downloading ? Text(l10n.downloadingUpdate(((state.progress ?? 0) * 100).round())) : null,
            trailing: state.status == UpdateStatus.available
                ? FilledButton(
                    onPressed: () {
                      if (cubit.config.installsInApp) cubit.startUpdate();
                      showUpdateDialog(context);
                    },
                    child: Text(l10n.updateNow),
                  )
                : null,
            onTap: () => showUpdateDialog(context),
          );
        }

        final checking = state.status == UpdateStatus.checking;
        final subtitle = switch (state.status) {
          UpdateStatus.upToDate => l10n.upToDate,
          UpdateStatus.failed => l10n.updateError(state.error ?? UpdateError.network),
          _ => null,
        };
        return ListTile(
          leading: const Icon(Icons.update_rounded),
          title: Text(l10n.checkForUpdates),
          subtitle: subtitle == null ? null : Text(subtitle, style: theme.textTheme.bodySmall),
          trailing: checking
              ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5))
              : null,
          onTap: checking ? null : cubit.check,
        );
      },
    );
  }
}
