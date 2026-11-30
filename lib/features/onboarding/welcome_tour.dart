import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/presentation/widgets/ui.dart';
import '../../core/theme/app_theme.dart';

enum WelcomeChoice { example, scratch }

/// Вводный тур: несколько экранов о том, как устроен бюджет.
/// Последний экран зависит от режима: в демо предлагает заполнить пример,
/// в аккаунте — начать с шаблона. Возвращает выбор пользователя
/// (null — тур закрыт без выбора).
Future<WelcomeChoice?> showWelcomeTour(BuildContext context, {required bool demo, bool offerExample = true}) {
  return showDialog<WelcomeChoice>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _WelcomeTour(demo: demo, offerExample: offerExample),
  );
}

class _TourPage {
  final IconData icon;
  final String title;
  final String body;
  const _TourPage(this.icon, this.title, this.body);
}

class _WelcomeTour extends StatefulWidget {
  final bool demo;
  final bool offerExample;
  const _WelcomeTour({required this.demo, required this.offerExample});

  @override
  State<_WelcomeTour> createState() => _WelcomeTourState();
}

class _WelcomeTourState extends State<_WelcomeTour> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int page) {
    _controller.animateToPage(page, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);

    final pages = [
      _TourPage(Icons.account_balance_wallet_rounded, l10n.tourWelcomeTitle, l10n.tourWelcomeBody),
      _TourPage(Icons.date_range_rounded, l10n.tourPeriodTitle, l10n.tourPeriodBody),
      _TourPage(Icons.savings_rounded, l10n.tourSavingsTitle, l10n.tourSavingsBody),
      _TourPage(Icons.pie_chart_rounded, l10n.tourIncomeTitle, l10n.tourIncomeBody),
      widget.demo
          ? _TourPage(Icons.science_rounded, l10n.tourDemoTitle, l10n.tourDemoBody)
          : _TourPage(Icons.cloud_done_rounded, l10n.tourAccountTitle, l10n.tourAccountBody),
    ];
    final isLast = _page == pages.length - 1;

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 640),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: isLast
                    ? const SizedBox(height: 40)
                    : TextButton(onPressed: () => _go(pages.length - 1), child: Text(l10n.skip)),
              ),
              Flexible(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: [
                    for (final page in pages)
                      SingleChildScrollView(
                        child: Column(
                          children: [
                            const SizedBox(height: 8),
                            Container(
                              width: 88,
                              height: 88,
                              decoration: BoxDecoration(
                                gradient: p.brand,
                                borderRadius: BorderRadius.circular(28),
                                boxShadow: [
                                  BoxShadow(
                                    color: p.brandGradient.first.withValues(alpha: 0.3),
                                    blurRadius: 24,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Icon(page.icon, color: Colors.white, size: 44),
                            ),
                            const SizedBox(height: 28),
                            Text(page.title, textAlign: TextAlign.center, style: theme.textTheme.headlineSmall),
                            const SizedBox(height: 14),
                            Text(
                              page.body,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge?.copyWith(color: p.muted, height: 1.45),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < pages.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _page ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        gradient: i == _page ? p.brand : null,
                        color: i == _page ? null : p.muted.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              if (isLast && !widget.offerExample)
                GradientButton(
                  label: l10n.gotIt,
                  icon: Icons.check_rounded,
                  onPressed: () => Navigator.pop(context, WelcomeChoice.scratch),
                )
              else if (isLast) ...[
                GradientButton(
                  label: widget.demo ? l10n.fillWithExample : l10n.startWithTemplate,
                  icon: Icons.auto_awesome_rounded,
                  onPressed: () => Navigator.pop(context, WelcomeChoice.example),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, WelcomeChoice.scratch),
                    child: Text(l10n.startFromScratch),
                  ),
                ),
              ] else
                Row(
                  children: [
                    if (_page > 0) TextButton(onPressed: () => _go(_page - 1), child: Text(l10n.back)),
                    const Spacer(),
                    GradientButton(
                      label: l10n.next,
                      icon: Icons.arrow_forward_rounded,
                      expand: false,
                      onPressed: () => _go(_page + 1),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
