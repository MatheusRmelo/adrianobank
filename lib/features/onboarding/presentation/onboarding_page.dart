import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_theme.dart';
import '../../../core/widgets/kit.dart';
import 'onboarding_art.dart';
import '../../../l10n/l10n.dart';

/// Tutorial de quatro passos, que pode ser pulado. O último pede uma escolha
/// de privacidade, já aplicada ao entrar no app.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    required this.onChoose,
    required this.onSkip,
    super.key,
  });

  /// Recebe se os valores devem começar ocultos.
  final ValueChanged<bool> onChoose;
  final VoidCallback onSkip;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static List<(Widget, String, String)> _stepsOf(L10n l10n) => [
    (
      const BalanceArt(),
      l10n.onboardingBalanceTitle,
      l10n.onboardingBalanceText,
    ),
    (
      const StatementArt(),
      l10n.onboardingStatementTitle,
      l10n.onboardingStatementText,
    ),
    (const CryptoArt(), l10n.onboardingCryptoTitle, l10n.onboardingCryptoText),
    (
      const PrivacyArt(),
      l10n.onboardingPrivacyTitle,
      l10n.onboardingPrivacyText,
    ),
  ];

  static const _stepCount = 4;

  final PageController _pages = PageController();
  int _step = 0;

  bool get _isLast => _step == _stepCount - 1;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int step) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(step);
    } else {
      _pages.animateToPage(
        step,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.onHeroOverlay,
      child: PopScope(
        // Voltar do sistema retorna um passo antes de sair.
        canPop: _step == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _go(_step - 1);
        },
        child: Scaffold(
          backgroundColor: colors.hero,
          body: HeroBackground(
            child: SafeArea(
              child: Column(
                children: [
                  _header(context),
                  Expanded(
                    child: PageView(
                      controller: _pages,
                      onPageChanged: (step) => setState(() => _step = step),
                      children: [
                        for (final (art, title, text) in _stepsOf(context.l10n))
                          _Step(art: art, title: title, text: text),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    child: _isLast
                        ? Column(
                            children: [
                              AppButton(
                                label: context.l10n.showMyValues,
                                icon: AppIcons.show,
                                tone: ButtonTone.accent,
                                onTap: () => widget.onChoose(false),
                              ),
                              const SizedBox(height: 10),
                              AppButton(
                                label: context.l10n.startHidden,
                                icon: AppIcons.hide,
                                tone: ButtonTone.quiet,
                                onTap: () => widget.onChoose(true),
                              ),
                            ],
                          )
                        : AppButton(
                            label: context.l10n.next,
                            tone: ButtonTone.accent,
                            onTap: () => _go(_step + 1),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Row(
        children: [
          if (_step > 0)
            RoundButton(
              icon: AppIcons.back,
              label: context.l10n.previousStep,
              foreground: colors.onHero,
              background: colors.heroDetail,
              onTap: () => _go(_step - 1),
            )
          else
            const SizedBox.square(
              dimension: 48,
              child: Center(child: BrandMark(size: 28)),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Semantics(
              label: context.l10n.stepOf(_step + 1, _stepCount),
              child: Row(
                spacing: 6,
                children: [
                  for (var i = 0; i < _stepCount; i++)
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        height: 4,
                        decoration: BoxDecoration(
                          color: i <= _step ? colors.accent : colors.heroDetail,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          LinkButton(
            label: context.l10n.skip,
            color: colors.onHero,
            onTap: widget.onSkip,
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.art, required this.title, required this.text});

  final Widget art;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              // Ilustração: o texto abaixo já diz tudo ao leitor de tela.
              ExcludeSemantics(
                child: MediaQuery.withNoTextScaling(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 340),
                      child: Theme(
                        // Os cartões da ilustração são sempre claros.
                        data: AppTheme.light,
                        child: art,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 36),
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: context.texts.headlineMedium?.copyWith(
                    color: colors.onHero,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                text,
                style: context.texts.bodyMedium?.copyWith(
                  color: colors.onHeroMuted,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
