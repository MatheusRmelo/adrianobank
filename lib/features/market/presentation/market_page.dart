import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/formatters.dart';
import '../../../core/widgets/app_theme.dart';
import '../../../core/widgets/state_views.dart';
import '../../preferences/presentation/preferences_cubit.dart';
import '../domain/market.dart';
import '../domain/portfolio.dart';
import 'market_cubit.dart';

class MarketPage extends StatelessWidget {
  const MarketPage({
    required this.formatters,
    required this.onOpenAsset,
    required this.onOpenAttribution,
    super.key,
  });

  final Formatters formatters;
  final ValueChanged<CryptoAsset> onOpenAsset;
  final VoidCallback onOpenAttribution;

  @override
  Widget build(BuildContext context) {
    final hidden = context.select<PreferencesCubit, bool>(
      (cubit) => cubit.state.hideBalance,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Cripto')),
      body: RefreshIndicator(
        onRefresh: () => context.read<MarketCubit>().load(force: true),
        child: BlocBuilder<MarketCubit, MarketState>(
          builder: (context, state) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: _content(context, state, hidden),
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, MarketState state, bool hidden) {
    final portfolio = state.portfolio;
    final quotes = state.quotes;
    final failure = state.failure;

    if (portfolio == null) {
      return [
        if (failure == null)
          const SkeletonList(count: 4)
        else
          MessageView.failure(failure),
      ];
    }
    if (portfolio.holdings.isEmpty) {
      return const [
        MessageView(
          icon: Icons.currency_bitcoin,
          title: 'Você ainda não tem cripto',
          message: 'Suas posições vão aparecer aqui.',
        ),
      ];
    }
    final total = portfolio.total;
    return [
      if (quotes != null && quotes.isStale)
        NoticeBanner(
          icon: Icons.cloud_off_outlined,
          message:
              'Não foi possível atualizar. Cotações de '
              '${formatters.dateTime(quotes.fetchedAt)}.',
        )
      else if (failure != null)
        NoticeBanner(
          icon: Icons.error_outline,
          message: failureMessage(failure),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Valor estimado',
              style: TextStyle(color: context.colors.muted),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: total == null
                  ? Text(
                      state.isLoading ? 'Calculando…' : 'Indisponível',
                      style: context.texts.headlineMedium,
                    )
                  : PrivateText(
                      formatters.money(total),
                      hidden: hidden,
                      style: context.texts.displaySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
            Text(
              'Não faz parte do saldo disponível.'
              '${quotes == null ? '' : ' Atualizado em '
                        '${formatters.dateTime(quotes.fetchedAt)}.'}',
              style: context.texts.bodySmall?.copyWith(
                color: context.colors.muted,
              ),
            ),
            if (failure != null) ...[
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => context.read<MarketCubit>().load(force: true),
                child: const Text('Tentar novamente'),
              ),
            ],
          ],
        ),
      ),
      for (final holding in portfolio.holdings)
        _HoldingTile(
          holding: holding,
          hidden: hidden,
          formatters: formatters,
          onTap: () => onOpenAsset(holding.position.asset),
        ),
      Padding(
        padding: const EdgeInsets.all(12),
        child: TextButton(
          onPressed: onOpenAttribution,
          child: const Text('Data provided by CoinGecko'),
        ),
      ),
    ];
  }
}

class _HoldingTile extends StatelessWidget {
  const _HoldingTile({
    required this.holding,
    required this.hidden,
    required this.formatters,
    required this.onTap,
  });

  final Holding holding;
  final bool hidden;
  final Formatters formatters;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final asset = holding.position.asset;
    final value = holding.value;
    final change = holding.quote?.change24h;
    return MergeSemantics(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        leading: CircleAvatar(
          backgroundColor: context.theme.colorScheme.surfaceContainerHighest,
          child: Text(
            asset.symbol,
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontSize: 11,
              color: context.theme.colorScheme.onSurface,
            ),
          ),
        ),
        title: Text(asset.label),
        subtitle: Text(
          [
            if (!hidden)
              '${formatters.quantity(holding.position.quantity)} '
                  '${asset.symbol}',
            if (change != null) '${formatters.percent(change)} em 24 h',
          ].join('\n'),
        ),
        trailing: value == null
            ? const Text('—', semanticsLabel: 'Cotação indisponível')
            : PrivateText(
                formatters.money(value),
                hidden: hidden,
                style: context.texts.bodyLarge,
              ),
        onTap: onTap,
      ),
    );
  }
}
