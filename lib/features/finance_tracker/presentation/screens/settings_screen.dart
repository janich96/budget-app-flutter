import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/currency/app_currency.dart';
import '../../../../core/currency/currency_cubit.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../cubit/finance_cubit.dart';
import '../cubit/finance_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings, style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: BlocBuilder<FinanceCubit, FinanceState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _SectionHeader(title: l10n.chooseLanguage),
              BlocBuilder<LocaleCubit, Locale>(
                builder: (context, locale) {
                  return ListTile(
                    leading: const Icon(Icons.language_outlined),
                    title: Text(l10n.chooseLanguage),
                    subtitle: Text(locale.languageCode == 'en' ? l10n.english : l10n.russian),
                    onTap: () => _showLanguageDialog(context, locale),
                  );
                },
              ),
              const Divider(height: 40),
              _SectionHeader(title: l10n.currency),
              BlocBuilder<CurrencyCubit, AppCurrency>(
                builder: (context, currency) {
                  return ListTile(
                    leading: const Icon(Icons.currency_exchange_outlined),
                    title: Text(l10n.currency),
                    subtitle: Text('${l10n.currencyName(currency)} (${currency.symbol})'),
                    onTap: () => _showCurrencyDialog(context, currency),
                  );
                },
              ),
              const Divider(height: 40),
              _SectionHeader(title: l10n.theme),
              BlocBuilder<ThemeCubit, ThemeMode>(
                builder: (context, themeMode) {
                  return ListTile(
                    leading: const Icon(Icons.palette_outlined),
                    title: Text(l10n.theme),
                    subtitle: Text(_getThemeName(context, themeMode)),
                    onTap: () => _showThemeDialog(context, themeMode),
                  );
                },
              ),
              const Divider(height: 40),
              _SectionHeader(title: l10n.user),
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(l10n.user),
                subtitle: Text(l10n.loggedIn),
                trailing: IconButton(
                  icon: const Icon(Icons.logout, color: Colors.red),
                  onPressed: () async {
                    await context.read<AuthCubit>().signOut();
                    if (context.mounted) context.go('/login');
                  },
                ),
              ),
              const Divider(height: 40),
              _SectionHeader(title: l10n.appName),
              ListTile(
                title: Text(l10n.version),
                trailing: const Text('1.0.0'),
              ),
              ListTile(
                title: Text(l10n.madeWithLove),
              ),
              const Divider(height: 40),
              OutlinedButton.icon(
                icon: const Icon(Icons.logout, color: Colors.red),
                label: Text(l10n.signOut, style: const TextStyle(color: Colors.red)),
                onPressed: () async {
                  await context.read<AuthCubit>().signOut();
                  if (context.mounted) context.go('/login');
                },
              ),
            ],
          );
        },
      ),
    );
  }

  /// Диалог выбора одного варианта из списка.
  void _showChoiceDialog<T>(
    BuildContext context, {
    required String title,
    required T current,
    required List<({T value, String label, String? trailing})> options,
    required void Function(T value) onSelected,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        content: SizedBox(
          width: double.maxFinite,
          child: RadioGroup<T>(
            groupValue: current,
            onChanged: (val) {
              if (val != null) onSelected(val);
              Navigator.pop(dialogContext);
            },
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final option in options)
                  RadioListTile<T>(
                    title: Text(option.label),
                    secondary: option.trailing == null
                        ? null
                        : Text(option.trailing!, style: Theme.of(dialogContext).textTheme.titleMedium),
                    value: option.value,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, Locale currentLocale) {
    final l10n = AppLocalizations.of(context);
    _showChoiceDialog<String>(
      context,
      title: l10n.chooseLanguage,
      current: currentLocale.languageCode,
      options: [
        (value: 'ru', label: l10n.russian, trailing: null),
        (value: 'en', label: l10n.english, trailing: null),
      ],
      onSelected: (code) => context.read<LocaleCubit>().setLocale(Locale(code)),
    );
  }

  void _showCurrencyDialog(BuildContext context, AppCurrency currentCurrency) {
    final l10n = AppLocalizations.of(context);
    _showChoiceDialog<AppCurrency>(
      context,
      title: l10n.chooseCurrency,
      current: currentCurrency,
      options: [
        for (final currency in AppCurrency.values)
          (value: currency, label: l10n.currencyName(currency), trailing: currency.symbol),
      ],
      onSelected: (currency) => context.read<CurrencyCubit>().setCurrency(currency),
    );
  }

  void _showThemeDialog(BuildContext context, ThemeMode currentMode) {
    final l10n = AppLocalizations.of(context);
    _showChoiceDialog<ThemeMode>(
      context,
      title: l10n.chooseTheme,
      current: currentMode,
      options: [
        (value: ThemeMode.system, label: l10n.systemTheme, trailing: null),
        (value: ThemeMode.light, label: l10n.lightTheme, trailing: null),
        (value: ThemeMode.dark, label: l10n.darkTheme, trailing: null),
      ],
      onSelected: (mode) => context.read<ThemeCubit>().updateTheme(mode),
    );
  }

  String _getThemeName(BuildContext context, ThemeMode mode) {
    final l10n = AppLocalizations.of(context);
    switch (mode) {
      case ThemeMode.system:
        return l10n.systemTheme;
      case ThemeMode.light:
        return l10n.lightTheme;
      case ThemeMode.dark:
        return l10n.darkTheme;
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}
