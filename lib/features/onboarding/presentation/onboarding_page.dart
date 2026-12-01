import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_theme.dart';
import '../../../core/widgets/kit.dart';
import 'onboarding_art.dart';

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
  static const _steps = <(Widget, String, String)>[
    (
      BalanceArt(),
      'Seu dinheiro, sem conta de cabeça',
      'O saldo já desconta o que está pendente. O que você vê é o que pode '
          'usar.',
    ),
    (
      StatementArt(),
      'Ache qualquer transação',
      'Busque pelo nome, filtre com um toque e veja para onde foi cada real. '
          'Sem internet, o extrato continua aqui.',
    ),
    (
      CryptoArt(),
      'Cripto fica à parte',
      'A carteira acompanha o mercado e nunca se mistura com o saldo da sua '
          'conta.',
    ),
    (
      PrivacyArt(),
      'Como você prefere começar?',
      'Dá para mudar quando quiser, no ícone de olho.',
    ),
  ];

  final PageController _pages = PageController();
  int _step = 0;

  bool get _isLast => _step == _steps.length - 1;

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
                        for (final (art, title, text) in _steps)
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
                                label: 'Mostrar meus valores',
                                icon: AppIcons.show,
                                tone: ButtonTone.accent,
                                onTap: () => widget.onChoose(false),
                              ),
                              const SizedBox(height: 10),
                              AppButton(
                                label: 'Começar com valores ocultos',
                                icon: AppIcons.hide,
                                tone: ButtonTone.quiet,
                                onTap: () => widget.onChoose(true),
                              ),
                            ],
                          )
                        : AppButton(
                            label: 'Continuar',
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
              label: 'Passo anterior',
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
              label: 'Passo ${_step + 1} de ${_steps.length}',
              child: Row(
                spacing: 6,
                children: [
                  for (var i = 0; i < _steps.length; i++)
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
            label: 'Pular',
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
