import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show TextInput;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/presentation/screens/main_shell.dart' show AppLogo;
import '../../../../core/router/app_router.dart' show takePendingLocation;
import '../../../../core/theme/app_theme.dart';
import '../../domain/auth_failure.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../../../../core/presentation/widgets/app_notice.dart';

/// Что именно сейчас выполняется — чтобы индикатор загрузки был на нажатой кнопке.
enum _Action { google, email, reset }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static const _minPasswordLength = 6;

  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();

  /// Регистрация нового аккаунта вместо входа.
  bool _signUp = false;
  bool _obscurePassword = true;
  String? _emailError;
  String? _passwordError;
  _Action? _action;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _signInWithGoogle() {
    setState(() => _action = _Action.google);
    context.read<AuthCubit>().signInWithGoogle();
  }

  void _submitEmail() {
    final l10n = AppLocalizations.of(context);
    final email = _email.text.trim();
    final password = _password.text;
    final emailError = _emailPattern.hasMatch(email) ? null : l10n.enterValidEmail;
    final passwordError = password.isEmpty
        ? l10n.enterPassword
        : (_signUp && password.length < _minPasswordLength ? l10n.passwordTooShort : null);
    setState(() {
      _emailError = emailError;
      _passwordError = passwordError;
    });
    if (emailError != null || passwordError != null) return;

    setState(() => _action = _Action.email);
    final cubit = context.read<AuthCubit>();
    _signUp ? cubit.signUpWithEmail(email, password) : cubit.signInWithEmail(email, password);
  }

  Future<void> _resetPassword() async {
    final l10n = AppLocalizations.of(context);
    final email = _email.text.trim();
    if (!_emailPattern.hasMatch(email)) {
      setState(() => _emailError = l10n.enterEmailForReset);
      return;
    }
    setState(() => _action = _Action.reset);
    final sent = await context.read<AuthCubit>().sendPasswordReset(email);
    if (sent && mounted) showAppNotice(context, l10n.passwordResetSent(email), kind: NoticeKind.success);
  }

  void _onError(String message, AuthErrorCode? code) {
    final l10n = AppLocalizations.of(context);
    // Ошибки одного поля показываем у поля, остальные — уведомлением.
    switch (code) {
      case AuthErrorCode.invalidEmail:
        setState(() => _emailError = l10n.authError(code!));
      case AuthErrorCode.weakPassword:
        setState(() => _passwordError = l10n.authError(code!));
      case null:
        showAppNotice(context, message, kind: NoticeKind.error);
      default:
        showAppNotice(context, l10n.authError(code), kind: NoticeKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);

    return Scaffold(
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          state.maybeWhen(
            authenticated: (_) {
              // Предложить сохранить почту и пароль в менеджере паролей.
              if (_action == _Action.email) TextInput.finishAutofillContext();
              context.go(takePendingLocation());
            },
            demoMode: () => context.go(takePendingLocation()),
            error: _onError,
            orElse: () {},
          );
        },
        builder: (context, state) {
          final loading = state.maybeWhen(loading: () => true, orElse: () => false);
          final action = loading ? _action : null;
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
                              _GoogleButton(
                                label: l10n.signInWithGoogle,
                                busy: action == _Action.google,
                                onPressed: loading ? null : _signInWithGoogle,
                              ),
                              const SizedBox(height: 20),
                              _OrDivider(label: l10n.orSignInWithEmail),
                              const SizedBox(height: 16),
                              _buildEmailForm(l10n, loading: loading, action: action),
                              const SizedBox(height: 8),
                              OutlinedButton(
                                onPressed: loading ? null : () => context.read<AuthCubit>().enterDemoMode(),
                                child: Text(l10n.tryDemoMode),
                              ),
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

  Widget _buildEmailForm(AppLocalizations l10n, {required bool loading, required _Action? action}) {
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _email,
            enabled: !loading,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autocorrect: false,
            enableSuggestions: false,
            autofillHints: const [AutofillHints.email, AutofillHints.username],
            decoration: InputDecoration(
              labelText: l10n.emailLabel,
              prefixIcon: const Icon(Icons.mail_outline_rounded),
              errorText: _emailError,
              errorMaxLines: 3,
            ),
            onChanged: (_) {
              if (_emailError != null) setState(() => _emailError = null);
            },
            onSubmitted: (_) => _passwordFocus.requestFocus(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            focusNode: _passwordFocus,
            enabled: !loading,
            obscureText: _obscurePassword,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.done,
            autofillHints: [_signUp ? AutofillHints.newPassword : AutofillHints.password],
            decoration: InputDecoration(
              labelText: l10n.passwordLabel,
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              helperText: _signUp ? l10n.newPasswordHint : null,
              errorText: _passwordError,
              errorMaxLines: 3,
              suffixIcon: IconButton(
                tooltip: _obscurePassword ? l10n.showPassword : l10n.hidePassword,
                icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            onChanged: (_) {
              if (_passwordError != null) setState(() => _passwordError = null);
            },
            onSubmitted: (_) => _submitEmail(),
          ),
          if (_signUp)
            const SizedBox(height: 16)
          else
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: loading ? null : _resetPassword,
                child: action == _Action.reset ? const _Spinner() : Text(l10n.forgotPassword),
              ),
            ),
          FilledButton(
            onPressed: loading ? null : _submitEmail,
            child: action == _Action.email ? const _Spinner() : Text(_signUp ? l10n.createAccount : l10n.signInAction),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: loading
                ? null
                : () => setState(() {
                      _signUp = !_signUp;
                      _passwordError = null;
                    }),
            child: Text(_signUp ? l10n.haveAccountAlready : l10n.noAccountYet),
          ),
        ],
      ),
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner();

  @override
  Widget build(BuildContext context) =>
      const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5));
}

class _OrDivider extends StatelessWidget {
  final String label;
  const _OrDivider({required this.label});

  @override
  Widget build(BuildContext context) {
    final muted = AppPalette.of(context).muted;
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: muted)),
        ),
        const Expanded(child: Divider()),
      ],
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
  final bool busy;
  final VoidCallback? onPressed;
  const _GoogleButton({required this.label, required this.onPressed, this.busy = false});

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
      child: busy
          ? const _Spinner()
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('G',
                    style: theme.textTheme.titleLarge
                        ?.copyWith(color: const Color(0xFF4285F4), fontWeight: FontWeight.w900)),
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
