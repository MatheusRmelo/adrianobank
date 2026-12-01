import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/config/env.dart';
import '../core/format/formatters.dart';
import '../core/network/mock_scenario.dart';
import '../core/time/period.dart';
import '../core/widgets/state_views.dart';
import '../features/dashboard/presentation/dashboard_bloc.dart';
import '../features/dashboard/presentation/dashboard_page.dart';
import '../features/market/domain/market.dart';
import '../features/market/presentation/asset_detail_page.dart';
import '../features/market/presentation/market_cubit.dart';
import '../features/market/presentation/market_page.dart';
import '../features/preferences/presentation/settings_sheet.dart';
import '../features/transactions/domain/transaction.dart';
import '../features/transactions/presentation/detail/transaction_detail_cubit.dart';
import '../features/transactions/presentation/detail/transaction_detail_page.dart';
import '../features/transactions/presentation/statement/statement_bloc.dart';
import '../features/transactions/presentation/statement/statement_page.dart';
import '../features/transactions/presentation/sync/sync_cubit.dart';

abstract final class Routes {
  static const dashboard = 'dashboard';
  static const statement = 'statement';
  static const transaction = 'transaction-detail';
  static const market = 'market';
  static const asset = 'asset-detail';
}

GoRouter buildRouter(GetIt di) {
  final root = GlobalKey<NavigatorState>();
  final formatters = di<Formatters>();
  final periods = di<PeriodResolver>();

  // push mantém a tela de origem viva: filtros e posição são preservados.
  void openTransaction(BuildContext context, Transaction item) => unawaited(
    context.pushNamed(Routes.transaction, pathParameters: {'id': item.id}),
  );

  return GoRouter(
    navigatorKey: root,
    errorBuilder: (context, _) => Scaffold(
      body: Center(
        child: MessageView(
          icon: Icons.explore_off_outlined,
          title: 'Página não encontrada',
          actionLabel: 'Ir para o início',
          onAction: () => context.goNamed(Routes.dashboard),
        ),
      ),
    ),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _Shell(shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                name: Routes.dashboard,
                builder: (context, state) => BlocProvider(
                  create: (_) => di<DashboardBloc>(),
                  child: Builder(
                    builder: (context) => DashboardPage(
                      formatters: formatters,
                      periods: periods,
                      onOpenTransaction: (item) =>
                          openTransaction(context, item),
                      onOpenStatement: () => context.goNamed(Routes.statement),
                      onOpenSettings: () => _openSettings(context, di),
                    ),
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
                builder: (context, state) => BlocProvider(
                  create: (_) => di<StatementBloc>(),
                  child: StatementPage(
                    formatters: formatters,
                    periods: periods,
                    onOpenTransaction: (item) => openTransaction(context, item),
                  ),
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
                      child: TransactionDetailPage(formatters: formatters),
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
                    formatters: formatters,
                    onOpenAsset: (asset) => unawaited(
                      context.pushNamed(
                        Routes.asset,
                        pathParameters: {'id': asset.id},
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
                      return BlocProvider(
                        create: (_) {
                          final cubit = di<AssetHistoryCubit>(param1: asset);
                          unawaited(cubit.load());
                          return cubit;
                        },
                        child: AssetDetailPage(
                          asset: asset,
                          formatters: formatters,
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

void _openSettings(BuildContext context, GetIt di) {
  final sync = context.read<SyncCubit>();
  unawaited(
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => SettingsSheet(
        mock: di<Env>().isDev ? di<MockController>() : null,
        onScenarioChanged: () => unawaited(sync.refresh()),
      ),
    ),
  );
}

class _Shell extends StatelessWidget {
  const _Shell(this.shell);

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: shell,
    bottomNavigationBar: NavigationBar(
      selectedIndex: shell.currentIndex,
      onDestinationSelected: shell.goBranch,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Início',
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long),
          label: 'Extrato',
        ),
        NavigationDestination(
          icon: Icon(Icons.currency_bitcoin),
          label: 'Cripto',
        ),
      ],
    ),
  );
}
