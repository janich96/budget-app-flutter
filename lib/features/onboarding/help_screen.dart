import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/presentation/widgets/ui.dart';
import '../../core/theme/app_theme.dart';
import '../auth/presentation/cubit/auth_cubit.dart';
import 'help_content.dart';
import 'onboarding_flow.dart';
import 'onboarding_store.dart';

/// Справка: как устроен бюджет и как пользоваться приложением.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sections = helpSections(l10n.language);

    void close() => context.canPop() ? context.pop() : context.go('/settings');

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            PageBody(
              maxWidth: 860,
              child: PageHeader(
                title: l10n.help,
                subtitle: l10n.howItWorksSubtitle,
                leading: IconButton(onPressed: close, icon: const Icon(Icons.arrow_back_rounded)),
              ),
            ),
            PageBody(
              maxWidth: 860,
              child: Padding(
                padding: PageBody.padding(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          icon: const Icon(Icons.play_circle_outline_rounded),
                          label: Text(l10n.showTourAgain),
                          onPressed: () async {
                            await runWelcomeTour(context);
                            if (context.mounted) context.go('/dashboard');
                          },
                        ),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.rocket_launch_outlined),
                          label: Text(l10n.showChecklistAgain),
                          onPressed: () async {
                            final scope = onboardingScope(context.read<AuthCubit>().state);
                            await OnboardingStore.instance().set(scope, OnboardingStore.checklistHidden, false);
                            if (context.mounted) context.go('/dashboard');
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    for (final (index, section) in sections.indexed) ...[
                      _HelpCard(section: section, initiallyExpanded: index == 0),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HelpCard extends StatelessWidget {
  final HelpSection section;
  final bool initiallyExpanded;

  const _HelpCard({required this.section, required this.initiallyExpanded});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);

    return AppCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          shape: const Border(),
          collapsedShape: const Border(),
          tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
          leading: CategoryAvatar(color: theme.colorScheme.primary, icon: section.icon, size: 40),
          title: Text(section.title, style: theme.textTheme.titleSmall),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final paragraph in section.paragraphs)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: paragraph.startsWith('• ')
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 7, right: 10, left: 4),
                            child: Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(gradient: p.brand, shape: BoxShape.circle),
                            ),
                          ),
                          Expanded(
                            child: Text(paragraph.substring(2), style: theme.textTheme.bodyMedium?.copyWith(height: 1.45)),
                          ),
                        ],
                      )
                    : Text(paragraph, style: theme.textTheme.bodyMedium?.copyWith(height: 1.45)),
              ),
          ],
        ),
      ),
    );
  }
}
