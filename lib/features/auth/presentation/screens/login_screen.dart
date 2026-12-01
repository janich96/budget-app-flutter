import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/presentation/screens/main_shell.dart' show AppLogo;
import '../../../../core/theme/app_theme.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../../../../core/presentation/widgets/app_notice.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);

    return Scaffold(
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          state.maybeWhen(
            authenticated: (_) => context.go('/dashboard'),
            demoMode: () => context.go('/dashboard'),
            error: (m) => showAppNotice(context, m, kind: NoticeKind.error),
            orElse: () {},
          );
        },
        builder: (context, state) {
          final loading = state.maybeWhen(loading: () => true, orElse: () => false);
          return Stack(
            children: [
              // Декоративные световые пятна в фирменных цветах.
              Positioned(
                top: -160,
                left: -120,
                child: _Glow(color: p.brandGradient.first, size: 420),
              ),
              Positioned(
                bottom: -180,
                right: -140,
                child: _Glow(color: p.brandGradient.last, size: 460),
              ),
              SafeArea(
                child: Stack(
                  children: [
                    const Align(
                        alignment: Alignment.topRight,
                        child: Padding(padding: EdgeInsets.all(16), child: _LanguageSwitch())),
                    Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 72),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 400),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Center(child: AppLogo(size: 84)),
                              const SizedBox(height: 28),
                              Text(l10n.appName, textAlign: TextAlign.center, style: theme.textTheme.headlineMedium),
                              const SizedBox(height: 10),
                              Text(
                                l10n.loginTagline,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyLarge?.copyWith(color: p.muted),
                              ),
                              const SizedBox(height: 44),
                              if (loading)
                                const Center(child: CircularProgressIndicator())
                              else ...[
                                _GoogleButton(
                                  label: l10n.signInWithGoogle,
                                  onPressed: () => context.read<AuthCubit>().signInWithGoogle(),
                                ),
                                const SizedBox(height: 14),
                                OutlinedButton(
                                  onPressed: () => context.read<AuthCubit>().enterDemoMode(),
                                  child: Text(l10n.tryDemoMode),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  final Color color;
  final double size;
  const _Glow({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color.withValues(alpha: 0.35), color.withValues(alpha: 0)]),
        ),
      ),
    );
  }
}

class _GoogleButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const _GoogleButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1F2430),
        side: BorderSide(color: AppPalette.of(context).border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('G',
              style: theme.textTheme.titleLarge?.copyWith(color: const Color(0xFF4285F4), fontWeight: FontWeight.w900)),
          const SizedBox(width: 12),
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}

class _LanguageSwitch extends StatelessWidget {
  const _LanguageSwitch();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) {
        final selected = locale.languageCode == 'en' ? AppLanguage.en : AppLanguage.ru;
        return SegmentedButton<AppLanguage>(
          showSelectedIcon: false,
          style: SegmentedButton.styleFrom(visualDensity: VisualDensity.compact),
          segments: [
            ButtonSegment(value: AppLanguage.ru, label: Text(l10n.russian)),
            ButtonSegment(value: AppLanguage.en, label: Text(l10n.english)),
          ],
          selected: {selected},
          onSelectionChanged: (values) =>
              context.read<LocaleCubit>().setLocale(Locale(values.first == AppLanguage.en ? 'en' : 'ru')),
        );
      },
    );
  }
}
