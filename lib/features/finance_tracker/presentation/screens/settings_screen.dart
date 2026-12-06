import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../update/presentation/update_widgets.dart';

import '../../../../core/currency/app_currency.dart';
import '../../../../core/currency/currency_cubit.dart';
import '../../../../core/currency/money_format.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/presentation/widgets/ui.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../domain/entities/finance_snapshot.dart';
import '../../../onboarding/onboarding_flow.dart';
import '../../../onboarding/tutorial/tutorial_controller.dart';
import '../widgets/budget_dialogs.dart';
import '../widgets/finance_state_view.dart';
import '../widgets/period_format.dart';
import '../../../../core/presentation/widgets/app_dialog.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: FinanceStateView(
        builder: (context, data) {
          final sections = [
            _BudgetSection(data: data),
            const _AppearanceSection(),
            const _AccountSection(),
            _Section(
              title: l10n.help,
              icon: Icons.help_outline_rounded,
              children: [
                _SettingTile(
                  icon: Icons.menu_book_rounded,
                  title: l10n.howItWorks,
                  value: l10n.howItWorksSubtitle,
                  onTap: () => context.push('/help'),
                ),
                _SettingTile(
                  icon: Icons.school_outlined,
                  title: l10n.startTutorial,
                  value: l10n.tutorialSubtitle,
                  onTap: () => runWelcomeTour(context),
                ),
              ],
            ),
            _Section(
              title: l10n.about,
              icon: Icons.info_outline_rounded,
              children: [
                ListTile(title: Text(l10n.appName), subtitle: Text(l10n.madeWithLove), trailing: const _AppVersion()),
                const UpdateTile(),
              ],
            ),
          ];

          return ListView(
            padding: EdgeInsets.only(bottom: 32 + MediaQuery.paddingOf(context).bottom),
            children: [
              PageHeader(title: l10n.settings),
              PageBody(
                child: Padding(
                  padding: PageBody.padding(context),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth >= 900) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(children: [
                                sections[0],
                                const SizedBox(height: 20),
                                sections[3],
                                const SizedBox(height: 20),
                                sections[4],
                              ]),
                            ),
                            const SizedBox(width: 20),
                            Expanded(child: Column(children: [sections[1], const SizedBox(height: 20), sections[2]])),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          for (final s in sections) ...[s, const SizedBox(height: 20)],
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _Section({required this.title, required this.icon, required this.children});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Row(
              children: [
                Icon(icon, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 10),
                Text(title, style: theme.textTheme.titleMedium),
              ],
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;

  const _SettingTile({required this.icon, required this.title, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(value, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: p.muted)),
      trailing: Icon(Icons.chevron_right_rounded, color: p.muted),
      onTap: onTap,
    );
  }
}

class _BudgetSection extends StatelessWidget {
  final FinanceSnapshot data;
  const _BudgetSection({required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = data.budgetSettings;
    final remainder = data.accumulationCategories.where((a) => a.id == settings.remainderAccumulationId).firstOrNull;
    final currency = context.watch<CurrencyCubit>().state;

    return _Section(
      title: l10n.budget,
      icon: Icons.account_balance_wallet_outlined,
      children: [
        TutorialTarget(
          id: TutorialTargets.settingsCurrency,
          child: _SettingTile(
            icon: Icons.currency_exchange_rounded,
            title: l10n.currency,
            value: '${l10n.currencyName(currency)} (${currency.symbol})',
            onTap: () async {
              final chosen = await _pickCurrency(context, currency);
              if (chosen == null || !context.mounted) return;
              await context.read<CurrencyCubit>().setCurrency(chosen);
              tutorialController.emit(TutorialEvent.currencyChosen);
            },
          ),
        ),
        TutorialTarget(
          id: TutorialTargets.settingsPeriod,
          child: _SettingTile(
            icon: Icons.date_range_rounded,
            title: l10n.budgetPeriod,
            value: periodDescription(context, settings),
            onTap: () => editBudgetPeriod(context),
          ),
        ),
        TutorialTarget(
          id: TutorialTargets.settingsIncome,
          child: _SettingTile(
            icon: Icons.payments_outlined,
            title: l10n.incomePerPeriod,
            value: settings.hasIncome ? context.money(settings.income) : l10n.incomeNotSet,
            onTap: () => editIncome(context),
          ),
        ),
        TutorialTarget(
          id: TutorialTargets.settingsRemainder,
          child: _SettingTile(
            icon: Icons.savings_outlined,
            title: l10n.remainderSavings,
            value: remainder?.name ?? l10n.notSelected,
            onTap: () => editRemainderSavings(context),
          ),
        ),
      ],
    );
  }
}

class _AppearanceSection extends StatelessWidget {
  const _AppearanceSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = context.watch<LocaleCubit>().state;
    final themeMode = context.watch<ThemeCubit>().state;

    return _Section(
      title: l10n.appearance,
      icon: Icons.palette_outlined,
      children: [
        _SettingTile(
          icon: Icons.brightness_6_outlined,
          title: l10n.theme,
          value: _themeName(l10n, themeMode),
          onTap: () => _showChoiceDialog<ThemeMode>(
            context,
            title: l10n.chooseTheme,
            current: themeMode,
            options: [
              (value: ThemeMode.system, label: l10n.systemTheme, trailing: null),
              (value: ThemeMode.dark, label: l10n.darkTheme, trailing: null),
              (value: ThemeMode.light, label: l10n.lightTheme, trailing: null),
            ],
            onSelected: (mode) => context.read<ThemeCubit>().updateTheme(mode),
          ),
        ),
        _SettingTile(
          icon: Icons.translate_rounded,
          title: l10n.chooseLanguage,
          value: locale.languageCode == 'en' ? l10n.english : l10n.russian,
          onTap: () => _showChoiceDialog<String>(
            context,
            title: l10n.chooseLanguage,
            current: locale.languageCode,
            options: [
              (value: 'ru', label: l10n.russian, trailing: null),
              (value: 'en', label: l10n.english, trailing: null),
            ],
            onSelected: (code) => context.read<LocaleCubit>().setLocale(Locale(code)),
          ),
        ),
      ],
    );
  }

  static String _themeName(AppLocalizations l10n, ThemeMode mode) => switch (mode) {
        ThemeMode.system => l10n.systemTheme,
        ThemeMode.light => l10n.lightTheme,
        ThemeMode.dark => l10n.darkTheme,
      };
}

class _AccountSection extends StatelessWidget {
  const _AccountSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final auth = context.watch<AuthCubit>().state;
    final user = auth.maybeWhen(authenticated: (user) => user, orElse: () => null);

    final name = user?.displayName ?? user?.email ?? l10n.user;
    final subtitle = user == null ? l10n.demoModeAccount : (user.email ?? l10n.loggedIn);

    return _Section(
      title: l10n.account,
      icon: Icons.person_outline_rounded,
      children: [
        ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: theme.colorScheme.primary, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(
              name.isEmpty ? '?' : name.characters.first.toUpperCase(),
              style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onPrimary),
            ),
          ),
          title: Text(name, overflow: TextOverflow.ellipsis),
          subtitle: Text(subtitle, style: theme.textTheme.bodySmall),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: p.danger),
            icon: const Icon(Icons.logout_rounded),
            label: Text(l10n.signOut),
            onPressed: () async {
              await context.read<AuthCubit>().signOut();
              if (context.mounted) context.go('/login');
            },
          ),
        ),
      ],
    );
  }
}

/// Диалог выбора одного варианта из списка.
void _showChoiceDialog<T>(
  BuildContext context, {
  required String title,
  required T current,
  required List<({T value, String label, String? trailing})> options,
  required void Function(T value) onSelected,
}) {
  showAppDialog<void>(
    context: context,
    builder: (dialogContext) => AppDialog(
      title: title,
      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      content: SizedBox(
        width: 400,
        child: RadioGroup<T>(
          groupValue: current,
          onChanged: (val) {
            if (val != null) onSelected(val);
            Navigator.pop(dialogContext);
          },
          child: ClippedList(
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
          )),
        ),
      ),
    ),
  );
}

/// Версия из сборки: «3.0.0 (12)», где 12 — номер сборки CI.
class _AppVersion extends StatelessWidget {
  const _AppVersion();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        final info = snapshot.data;
        if (info == null) return const SizedBox.shrink();
        final build = info.buildNumber.isEmpty ? '' : ' (${info.buildNumber})';
        return Text('${info.version}$build', style: Theme.of(context).textTheme.bodyMedium);
      },
    );
  }
}

/// Выбор валюты с поиском по названию (на обоих языках), коду и символу.
Future<AppCurrency?> _pickCurrency(BuildContext context, AppCurrency current) {
  return showAppDialog<AppCurrency>(context: context, builder: (_) => _CurrencyDialog(current: current));
}

class _CurrencyDialog extends StatefulWidget {
  final AppCurrency current;
  const _CurrencyDialog({required this.current});

  @override
  State<_CurrencyDialog> createState() => _CurrencyDialogState();
}

class _CurrencyDialogState extends State<_CurrencyDialog> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final q = _query.trim().toLowerCase();
    final items = AppCurrency.values
        .where((c) =>
            q.isEmpty ||
            c.code.toLowerCase().contains(q) ||
            c.nameRu.toLowerCase().contains(q) ||
            c.nameEn.toLowerCase().contains(q) ||
            c.symbol.toLowerCase() == q)
        .toList();

    return AppDialog(
      title: l10n.chooseCurrency,
      contentPadding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
      content: SizedBox(
        width: 440,
        height: 480,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: TextField(
                decoration:
                    InputDecoration(prefixIcon: const Icon(Icons.search_rounded), hintText: l10n.searchCurrency),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ClippedList(
                  child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final c = items[i];
                  final selected = c == widget.current;
                  return ListTile(
                    selected: selected,
                    selectedTileColor: theme.colorScheme.primary.withValues(alpha: 0.12),
                    leading: SizedBox(
                      width: 44,
                      child: Center(child: Text(c.symbol, style: theme.textTheme.titleMedium)),
                    ),
                    title: Text(l10n.currencyName(c)),
                    subtitle: Text(c.code, style: theme.textTheme.bodySmall?.copyWith(color: p.muted)),
                    trailing: selected ? Icon(Icons.check_rounded, color: theme.colorScheme.primary) : null,
                    onTap: () => Navigator.pop(context, c),
                  );
                },
              )),
            ),
          ],
        ),
      ),
      actions: [DialogAction.cancel(l10n.cancel)],
    );
  }
}
