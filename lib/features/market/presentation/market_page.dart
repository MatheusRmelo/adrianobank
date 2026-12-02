import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/formatters.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_theme.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/state_views.dart';
import '../../preferences/presentation/preferences_cubit.dart';
import '../../preferences/presentation/privacy.dart';
import '../domain/market.dart';
import '../domain/portfolio.dart';
import 'market_cubit.dart';
import '../../../l10n/l10n.dart';

class MarketPage extends StatelessWidget {
  const MarketPage({
    required this.formatters,
    required this.onOpenAsset,
    required this.onOpenTrades,
    required this.onOpenAttribution,
    super.key,
  });

  final Formatters formatters;
  final ValueChanged<CryptoAsset> onOpenAsset;
  final VoidCallback onOpenTrades;
  final VoidCallback onOpenAttribution;

  @override
  Widget build(BuildContext context) {
    final hidden = context.select<PreferencesCubit, bool>(
      (cubit) => cubit.state.hideBalance,
    );
    return Scaffold(
      body: Column(
        children: [
          PageHeader(
            title: context.l10n.tabCrypto,
            large: true,
            trailing: const PrivacyButton(),
          ),
          Expanded(
            child: RefreshIndicator(
              color: context.colors.onAccent,
              backgroundColor: context.colors.accent,
              onRefresh: () => context.read<MarketCubit>().load(force: true),
              child: BlocBuilder<MarketCubit, MarketState>(
                builder: (context, state) => ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: _content(context, state, hidden),
                ),
              ),
            ),
          ),
        ],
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
      return [
        MessageView(
          icon: AppIcons.crypto,
          title: context.l10n.noCryptoTitle,
          message: context.l10n.noCryptoMessage,
        ),
      ];
    }
    return [
      if (quotes != null && quotes.isStale)
        NoticeBanner(
          icon: AppIcons.offline,
          message: context.l10n.quotesStale(
            formatters.dateTime(quotes.fetchedAt),
          ),
        )
      else if (failure != null)
        NoticeBanner(
          icon: AppIcons.error,
          message: failureMessage(context, failure),
        ),
      _Estimate(
        portfolio: portfolio,
        state: state,
        hidden: hidden,
        formatters: formatters,
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 4),
        child: SectionTitle(context.l10n.yourAssets),
      ),
      for (final holding in portfolio.holdings)
        _HoldingTile(
          holding: holding,
          hidden: hidden,
          formatters: formatters,
          onTap: () => onOpenAsset(holding.position.asset),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
        child: AppButton(
          label: context.l10n.seeMyPurchases,
          icon: AppIcons.statement,
          tone: ButtonTone.quiet,
          onTap: onOpenTrades,
        ),
      ),
      Center(
        child: LinkButton(
          label: context.l10n.coinGeckoAttribution,
          color: context.colors.muted,
          onTap: onOpenAttribution,
        ),
      ),
    ];
  }
}

class _Estimate extends StatelessWidget {
  const _Estimate({
    required this.portfolio,
    required this.state,
    required this.hidden,
    required this.formatters,
  });

  final Portfolio portfolio;
  final MarketState state;
  final bool hidden;
  final Formatters formatters;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final total = portfolio.total;
    final quotes = state.quotes;
    final style = context.texts.displaySmall?.copyWith(color: colors.onHero);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: HeroBackground(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.estimatedValue,
                  style: context.texts.bodySmall?.copyWith(
                    color: colors.onHeroMuted,
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: total == null
                      ? Text(
                          state.isLoading
                              ? context.l10n.calculating
                              : context.l10n.unavailable,
                          style: style,
                        )
                      : PrivateText(
                          formatters.money(total),
                          hidden: hidden,
                          style: style,
                        ),
                ),
                const SizedBox(height: 8),
                Text(
                  [
                    context.l10n.notInBalance,
                    if (quotes != null)
                      context.l10n.updatedAt(
                        formatters.dateTime(quotes.fetchedAt),
                      ),
                  ].join('\n'),
                  style: context.texts.bodySmall?.copyWith(
                    color: colors.onHeroMuted,
                  ),
                ),
                if (state.failure != null) ...[
                  const SizedBox(height: 16),
                  AppButton(
                    label: context.l10n.retry,
                    tone: ButtonTone.accent,
                    onTap: () => context.read<MarketCubit>().load(force: true),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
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
    final colors = context.colors;
    final asset = holding.position.asset;
    final value = holding.value;
    final change = holding.quote?.change24h;
    return Pressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.gutter,
          vertical: 12,
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                asset.symbol,
                textScaler: TextScaler.noScaling,
                style: context.texts.labelSmall,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(asset.label, style: context.texts.bodyLarge),
                  PrivateText(
                    '${formatters.quantity(holding.position.quantity)} '
                    '${asset.symbol}',
                    hidden: hidden,
                    style: context.texts.bodySmall?.copyWith(
                      color: colors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.38,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: value == null
                        ? Text(
                            '—',
                            semanticsLabel: context.l10n.quoteUnavailable,
                          )
                        : PrivateText(
                            formatters.money(value),
                            hidden: hidden,
                            style: context.texts.bodyLarge,
                          ),
                  ),
                  if (change != null)
                    Text(
                      context.l10n.change24h(formatters.percent(change)),
                      textAlign: TextAlign.end,
                      style: context.texts.bodySmall?.copyWith(
                        color: formatters.percent(change).startsWith('-')
                            ? colors.danger
                            : colors.income,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
