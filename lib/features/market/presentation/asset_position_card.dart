import 'package:decimal/decimal.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/formatters.dart';
import '../../../core/widgets/app_theme.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/state_views.dart';
import '../../preferences/presentation/preferences_cubit.dart';
import '../domain/asset_position.dart';
import '../domain/market.dart';
import 'market_cubit.dart';

/// Sua posição no ativo. Dado ausente aparece como indisponível, nunca zero.
class AssetPositionCard extends StatelessWidget {
  const AssetPositionCard({
    required this.asset,
    required this.formatters,
    super.key,
  });

  final CryptoAsset asset;
  final Formatters formatters;

  @override
  Widget build(BuildContext context) {
    final hidden = context.select<PreferencesCubit, bool>(
      (cubit) => cubit.state.hideBalance,
    );
    return BlocBuilder<AssetPositionCubit, AssetPositionState>(
      builder: (context, state) {
        final position = state.position;
        if (position == null || position.quantity <= Decimal.zero) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle('Sua posição'),
                const SizedBox(height: 8),
                _row(
                  context,
                  'Quantidade',
                  '${formatters.quantity(position.quantity)} ${asset.symbol}',
                  hidden,
                ),
                _row(
                  context,
                  'Preço médio',
                  position.averagePrice == null
                      ? null
                      : formatters.money(position.averagePrice!),
                  hidden,
                ),
                _row(
                  context,
                  'Total investido',
                  position.cost == null
                      ? null
                      : formatters.money(position.cost!),
                  hidden,
                ),
                _row(
                  context,
                  'Vale hoje',
                  position.value == null
                      ? null
                      : formatters.money(position.value!),
                  hidden,
                ),
                _row(
                  context,
                  'Resultado',
                  _result(position),
                  hidden,
                  color: switch (position.result?.cents) {
                    null || 0 => null,
                    < 0 => context.colors.danger,
                    _ => context.colors.income,
                  },
                ),
                if (position.cost == null)
                  Text(
                    'As compras registradas não explicam toda a quantidade, '
                    'então não calculamos o preço médio.',
                    style: context.texts.bodySmall?.copyWith(
                      color: context.colors.muted,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  String? _result(AssetPosition position) {
    final result = position.result;
    if (result == null) return null;
    final percent = position.resultPercent;
    final sign = result.cents > 0 ? '+' : '';
    return '$sign${formatters.money(result)}'
        '${percent == null ? '' : ' (${formatters.percent(percent)})'}';
  }

  Widget _row(
    BuildContext context,
    String label,
    String? value,
    bool hidden, {
    Color? color,
  }) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: context.texts.bodySmall?.copyWith(
                color: context.colors.muted,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 6,
            child: value == null
                ? Text(
                    'Indisponível',
                    textAlign: TextAlign.end,
                    style: context.texts.labelMedium,
                  )
                : PrivateText(
                    value,
                    hidden: hidden,
                    textAlign: TextAlign.end,
                    style: context.texts.labelMedium?.copyWith(
                      color: hidden ? null : color,
                    ),
                  ),
          ),
        ],
      ),
    ),
  );
}
