import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/formatters.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_theme.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/state_views.dart';
import '../../preferences/presentation/preferences_cubit.dart';
import '../../transactions/domain/ledger.dart';

/// Topo do início: marca, saldo e reserva.
class DashboardHero extends StatelessWidget {
  const DashboardHero({
    required this.balance,
    required this.hidden,
    required this.formatters,
    required this.onOpenProfile,
    required this.onOpenPending,
    super.key,
  });

  final Balance? balance;
  final bool hidden;
  final Formatters formatters;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenPending;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final balance = this.balance;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: HeroBackground(
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const BrandMark(size: 28),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'AdrianoBank',
                        style: context.texts.titleSmall?.copyWith(
                          color: colors.onHero,
                        ),
                      ),
                    ),
                    if (balance != null)
                      RoundButton(
                        icon: hidden ? AppIcons.hide : AppIcons.show,
                        label: hidden ? 'Exibir valores' : 'Ocultar valores',
                        foreground: colors.onHero,
                        background: colors.heroDetail,
                        onTap: context.read<PreferencesCubit>().toggleBalance,
                      ),
                    RoundButton(
                      icon: AppIcons.profile,
                      label: 'Perfil e ajustes',
                      foreground: colors.onHero,
                      background: colors.heroDetail,
                      onTap: onOpenProfile,
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text(
                  'Saldo disponível',
                  style: context.texts.bodySmall?.copyWith(
                    color: colors.onHeroMuted,
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: balance == null
                      ? Text(
                          'R\$ —',
                          semanticsLabel: 'Saldo ainda não disponível',
                          style: _amount(context),
                        )
                      : PrivateText(
                          key: const Key('balance'),
                          formatters.money(balance.available),
                          hidden: hidden,
                          style: _amount(context),
                        ),
                ),
                if (balance != null && !balance.reserved.isZero)
                  _Reserved(
                    text: hidden
                        ? 'Há saídas pendentes'
                        : '${formatters.money(balance.reserved)} '
                              'já reservados',
                    onTap: onOpenPending,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  TextStyle? _amount(BuildContext context) =>
      context.texts.displaySmall?.copyWith(color: context.colors.onHero);
}

class _Reserved extends StatelessWidget {
  const _Reserved({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Pressable(
        onTap: onTap,
        radius: 24,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Align(
            alignment: Alignment.centerLeft,
            heightFactor: 1,
            widthFactor: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: colors.accent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(AppIcons.pending, size: 16, color: colors.onAccent),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      text,
                      style: context.texts.labelMedium?.copyWith(
                        color: colors.onAccent,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(AppIcons.next, size: 16, color: colors.onAccent),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
