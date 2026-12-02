import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/config/env.dart';
import '../core/format/formatters.dart';
import '../core/network/mock_scenario.dart';
import '../core/share/image_sharer.dart';
import '../core/time/period.dart';
import '../core/widgets/app_icons.dart';
import '../core/widgets/state_views.dart';
import '../features/budgets/presentation/budgets_page.dart';
import '../features/dashboard/presentation/dashboard_bloc.dart';
import '../features/dashboard/presentation/dashboard_page.dart';
import '../features/market/domain/market.dart';
import '../features/market/presentation/asset_detail_page.dart';
import '../features/market/presentation/market_cubit.dart';
import '../features/market/presentation/market_page.dart';
import '../features/onboarding/presentation/onboarding_page.dart';
import '../features/preferences/presentation/preferences_cubit.dart';
import '../features/preferences/presentation/privacy.dart';
import '../features/preferences/presentation/profile_page.dart';
import '../features/transactions/domain/transaction.dart';
import '../features/transactions/domain/transaction_filter.dart';
import '../features/transactions/presentation/detail/transaction_detail_cubit.dart';
import '../features/transactions/presentation/detail/transaction_detail_page.dart';
import '../features/transactions/presentation/statement/statement_bloc.dart';
import '../features/transactions/presentation/statement/statement_page.dart';
import 'shell.dart';
import '../l10n/l10n.dart';

abstract final class Routes {
  static const onboarding = 'onboarding';
  static const dashboard = 'dashboard';
  static const statement = 'statement';
  static const transaction = 'transaction-detail';
  static const market = 'market';
  static const asset = 'asset-detail';
  static const profile = 'profile';
  static const budgets = 'budgets';
}

GoRouter buildRouter(GetIt di, PreferencesCubit preferences) {
  final root = GlobalKey<NavigatorState>();
  final base = di<Formatters>();

  /// Formatação no idioma atual do app.
  Formatters formattersOf(BuildContext context) =>
      base.forLanguage(Localizations.localeOf(context).languageCode);
  final periods = di<PeriodResolver>();

  // push mantém a tela de origem viva: filtros e posição são preservados.
  void openTransaction(BuildContext context, Transaction item) => unawaited(
    context.pushNamed(Routes.transaction, pathParameters: {'id': item.id}),
  );

  void openStatement(BuildContext context, TransactionFilter filter) {
    context.read<StatementBloc>().add(StatementFilterReplaced(filter));
    context.goNamed(Routes.statement);
  }

  /// Na primeira vez entra no app; ao rever, volta para onde estava.
  void leaveOnboarding(BuildContext context) {
    preferences.completeOnboarding();
    context.canPop() ? context.pop() : context.goNamed(Routes.dashboard);
  }

  return GoRouter(
    navigatorKey: root,
    redirect: (context, state) =>
        preferences.state.onboardingDone ||
            state.matchedLocation == '/boas-vindas'
        ? null
        : '/boas-vindas',
    errorBuilder: (context, _) => Scaffold(
      body: Center(
        child: MessageView(
          icon: AppIcons.lost,
          title: context.l10n.notFoundTitle,
          actionLabel: context.l10n.goHome,
          onAction: () => context.goNamed(Routes.dashboard),
        ),
      ),
    ),
    routes: [
      GoRoute(
        path: '/boas-vindas',
        name: Routes.onboarding,
        builder: (context, state) => OnboardingPage(
          onSkip: () => leaveOnboarding(context),
          onChoose: (hide) async {
            final result = await preferences.setHideBalance(hide: hide);
            if (!context.mounted) return;
            // Ao rever com o bloqueio ligado, exibir exige autenticação.
            if (reportAuth(context, result)) leaveOnboarding(context);
          },
        ),
      ),
      GoRoute(
        path: '/perfil',
        name: Routes.profile,
        builder: (context, state) => ProfilePage(
          formatters: formattersOf(context),
          mock: di<Env>().isDev ? di<MockController>() : null,
          onOpenBudgets: () => unawaited(context.pushNamed(Routes.budgets)),
          onOpenTutorial: () => unawaited(context.pushNamed(Routes.onboarding)),
        ),
      ),
      GoRoute(
        path: '/limites',
        name: Routes.budgets,
        builder: (context, state) => BudgetsPage(
          formatters: formattersOf(context),
          onOpenSpending: (category) => openStatement(
            context,
            TransactionFilter(
              types: const {TransactionType.debit},
              statuses: const {
                TransactionStatus.completed,
                TransactionStatus.pending,
              },
              categories: {category},
              period: const CurrentMonth(),
            ),
          ),
        ),
      ),
      StatefulShellRoute(
        builder: (context, state, shell) => AppShell(shell),
        navigatorContainerBuilder: (context, shell, children) =>
            ShellBranches(index: shell.currentIndex, children: children),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                name: Routes.dashboard,
                builder: (context, state) => BlocProvider(
                  create: (_) => di<DashboardBloc>(),
                  child: DashboardPage(
                    formatters: formattersOf(context),
                    periods: periods,
                    onOpenTransaction: (item) => openTransaction(context, item),
                    onOpenStatement: (filter) => openStatement(context, filter),
                    onOpenCrypto: () => context.goNamed(Routes.market),
                    onOpenBudgets: () =>
                        unawaited(context.pushNamed(Routes.budgets)),
                    onOpenProfile: () =>
                        unawaited(context.pushNamed(Routes.profile)),
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/extrato',
                name: Routes.statement,
                builder: (context, state) => StatementPage(
                  formatters: formattersOf(context),
                  periods: periods,
                  onOpenTransaction: (item) => openTransaction(context, item),
                ),
                routes: [
                  GoRoute(
                    path: ':id',
                    name: Routes.transaction,
                    parentNavigatorKey: root,
                    builder: (context, state) => BlocProvider(
                      create: (_) => di<TransactionDetailCubit>(
                        param1: state.pathParameters['id'] ?? '',
                      ),
                      child: TransactionDetailPage(
                        formatters: formattersOf(context),
                        sharer: di<ImageSharer>(),
                        onOpenSimilar: (item) => openStatement(
                          context,
                          TransactionFilter(query: item.description),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cripto',
                name: Routes.market,
                builder: (context, state) => BlocProvider(
                  create: (_) {
                    final cubit = di<MarketCubit>();
                    unawaited(cubit.load());
                    return cubit;
                  },
                  child: MarketPage(
                    formatters: formattersOf(context),
                    onOpenAsset: (asset) => unawaited(
                      context.pushNamed(
                        Routes.asset,
                        pathParameters: {'id': asset.id},
                      ),
                    ),
                    onOpenTrades: () => openStatement(
                      context,
                      const TransactionFilter(
                        categories: {TransactionCategory.crypto},
                      ),
                    ),
                    onOpenAttribution: () => unawaited(_openCoinGecko()),
                  ),
                ),
                routes: [
                  GoRoute(
                    path: ':id',
                    name: Routes.asset,
                    parentNavigatorKey: root,
                    redirect: (context, state) =>
                        CryptoAsset.byId(state.pathParameters['id'] ?? '') ==
                            null
                        ? '/cripto'
                        : null,
                    builder: (context, state) {
                      final asset = CryptoAsset.byId(
                        state.pathParameters['id']!,
                      )!;
                      return MultiBlocProvider(
                        providers: [
                          BlocProvider(
                            create: (_) {
                              final cubit = di<AssetHistoryCubit>(
                                param1: asset,
                              );
                              unawaited(cubit.load());
                              return cubit;
                            },
                          ),
                          BlocProvider(
                            lazy: false,
                            create: (_) {
                              final cubit = di<AssetPositionCubit>(
                                param1: asset,
                              );
                              unawaited(cubit.load());
                              return cubit;
                            },
                          ),
                        ],
                        child: AssetDetailPage(
                          asset: asset,
                          formatters: formattersOf(context),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

Future<void> _openCoinGecko() async {
  try {
    await launchUrl(
      Uri.https('www.coingecko.com', '/en/api'),
      mode: LaunchMode.externalApplication,
    );
  } on Exception {
    // Sem navegador disponível: o crédito continua visível na tela.
  }
}
