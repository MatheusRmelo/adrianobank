import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_theme.dart';
import '../../../core/widgets/kit.dart';
import '../../../l10n/l10n.dart';

// Ilustrações feitas com os componentes do próprio app, com dados fictícios.

class BalanceArt extends StatelessWidget {
  const BalanceArt({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.availableBalance, style: _muted(context)),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('R\$ 2.480,00', style: context.texts.displaySmall),
            ),
          ],
        ),
      ),
      Transform.translate(
        offset: const Offset(20, -14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: context.colors.accent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(AppIcons.pending, size: 16, color: context.colors.onAccent),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  context.l10n.reservedAmount('R\$ 120,00'),
                  style: context.texts.labelMedium?.copyWith(
                    color: context.colors.onAccent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class StatementArt extends StatelessWidget {
  const StatementArt({super.key});

  @override
  Widget build(BuildContext context) => _Card(
    child: Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              Icon(AppIcons.search, size: 18, color: context.colors.muted),
              const SizedBox(width: 10),
              Expanded(child: Text('mercado', style: context.texts.bodyMedium)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _row(context, AppIcons.food, 'Mercado do bairro', '- R\$ 86,40'),
        _row(context, AppIcons.food, 'Mercado Central', '- R\$ 142,10'),
        _row(
          context,
          AppIcons.transfer,
          'Reembolso mercado',
          '+ R\$ 50,00',
          credit: true,
        ),
      ],
    ),
  );

  Widget _row(
    BuildContext context,
    IconData icon,
    String title,
    String value, {
    bool credit = false,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return Row(
          children: [
            IconTile(
              icon: icon,
              size: 38,
              background: credit ? context.colors.incomeSurface : null,
              foreground: credit ? context.colors.income : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: context.texts.bodyLarge,
              ),
            ),
            // Em telas estreitas o valor encolhe em vez de estourar a linha.
            SizedBox(
              width: min(84, max(0, width - 50) * 0.45),
              child: FittedBox(
                alignment: Alignment.centerRight,
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: context.texts.labelMedium?.copyWith(
                    color: credit ? context.colors.income : null,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class CryptoArt extends StatelessWidget {
  const CryptoArt({super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: _box(
          context,
          AppIcons.home,
          context.l10n.artAccount,
          'R\$ 2.480',
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Container(
          width: 3,
          height: 96,
          decoration: BoxDecoration(
            color: context.colors.accent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
      Expanded(
        child: _box(
          context,
          AppIcons.crypto,
          context.l10n.tabCrypto,
          'R\$ 310',
        ),
      ),
    ],
  );

  Widget _box(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) => _Card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconTile(icon: icon),
        const SizedBox(height: 16),
        Text(label, style: _muted(context)),
        FittedBox(child: Text(value, style: context.texts.titleLarge)),
      ],
    ),
  );
}

class PrivacyArt extends StatelessWidget {
  const PrivacyArt({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _box(context, AppIcons.show, 'R\$ 2.480,00'),
      const SizedBox(height: 12),
      _box(context, AppIcons.hide, '••••••'),
    ],
  );

  Widget _box(BuildContext context, IconData icon, String value) => _Card(
    child: Row(
      children: [
        Expanded(child: Text(value, style: context.texts.headlineMedium)),
        IconTile(icon: icon),
      ],
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: context.colors.background,
      borderRadius: BorderRadius.circular(24),
    ),
    child: DefaultTextStyle(style: context.texts.bodyMedium!, child: child),
  );
}

TextStyle? _muted(BuildContext context) =>
    context.texts.bodySmall?.copyWith(color: context.colors.muted);
