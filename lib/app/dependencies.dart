import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../core/config/env.dart';
import '../core/database/app_database.dart';
import '../core/format/formatters.dart';
import '../core/network/api_client.dart';
import '../core/network/connectivity.dart';
import '../core/network/mock_scenario.dart';
import '../core/network/pinning.dart';
import '../core/observability/observability.dart';
import '../core/time/clock.dart';
import '../core/time/local_zone.dart';
import '../core/time/period.dart';
import '../core/share/image_sharer.dart';
import '../core/storage/secure_store.dart';
import '../features/budgets/data/secure_budget_repository.dart';
import '../features/budgets/domain/budget_repository.dart';
import '../features/budgets/domain/get_budgets.dart';
import '../features/budgets/presentation/budget_cubit.dart';
import '../features/preferences/data/local_authenticator.dart';
import '../features/preferences/domain/authenticator.dart';
import '../features/dashboard/domain/get_dashboard.dart';
import '../features/dashboard/presentation/dashboard_bloc.dart';
import '../features/market/data/market_local_datasource.dart';
import '../features/market/data/market_mock_adapter.dart';
import '../features/market/data/market_remote_datasource.dart';
import '../features/market/data/market_repository_impl.dart';
import '../features/market/domain/market.dart';
import '../features/market/domain/market_repository.dart';
import '../features/market/presentation/market_cubit.dart';
import '../features/preferences/domain/preferences.dart';
import '../features/preferences/presentation/preferences_cubit.dart';
import '../features/transactions/data/ledger_local_datasource.dart';
import '../features/transactions/data/ledger_remote_datasource.dart';
import '../features/transactions/data/mock/ledger_mock_adapter.dart';
import '../features/transactions/data/transaction_repository_impl.dart';
import '../features/transactions/domain/ledger_calculator.dart';
import '../features/transactions/domain/transaction_repository.dart';
import '../features/transactions/presentation/detail/transaction_detail_cubit.dart';
import '../features/transactions/presentation/statement/statement_bloc.dart';
import '../features/transactions/presentation/sync/sync_cubit.dart';

/// Raiz de composição: único lugar que conhece as implementações.
GetIt buildDependencies({
  required Env env,
  required AppDatabase database,
  required PreferencesRepository preferences,
  Authenticator? authenticator,
  SecureStore secureStore = const DeviceSecureStore(),
  ImageSharer sharer = const SystemImageSharer(),
  ConnectivityMonitor? connectivity,
  Clock clock = const SystemClock(),
  LocalZone zone = const DeviceZone(),
  ErrorReporter reporter = const SilentReporter(),
}) {
  final di = GetIt.asNewInstance();
  final monitor = connectivity ?? DeviceConnectivity();
  final mock = MockController();
  final periods = PeriodResolver(clock, zone);

  final ledgerClient = ApiClient(
    dio: _dio('https://ledger.adrianobank.invalid')
      ..httpClientAdapter = LedgerMockAdapter(mock, clock),
    connectivity: monitor,
    clock: clock,
    reporter: reporter,
  );
  final marketDio = _dio(
    'https://api.coingecko.com/api/v3',
    headers: {if (!env.isDev) 'x-cg-demo-api-key': env.apiKey},
  );
  marketDio.httpClientAdapter = env.isDev
      ? MarketMockAdapter(mock, clock)
      : pinnedAdapter();

  return di
    ..registerSingleton<Env>(env)
    ..registerSingleton<MockController>(mock)
    ..registerSingleton<PeriodResolver>(periods)
    ..registerSingleton<Formatters>(Formatters(zone))
    ..registerSingleton<TransactionRepository>(
      TransactionRepositoryImpl(
        ApiLedgerDataSource(ledgerClient),
        LedgerLocalDataSource(database),
        clock,
      ),
    )
    ..registerSingleton<MarketRepository>(
      MarketRepositoryImpl(
        CoinGeckoDataSource(
          ApiClient(
            dio: marketDio,
            connectivity: monitor,
            clock: clock,
            reporter: reporter,
          ),
        ),
        MarketLocalDataSource(database),
        clock,
      ),
    )
    ..registerSingleton<ImageSharer>(sharer)
    ..registerSingleton<BudgetRepository>(SecureBudgetRepository(secureStore))
    ..registerFactory(
      () =>
          PreferencesCubit(preferences, authenticator ?? LocalAuthenticator()),
    )
    ..registerFactory(
      () => BudgetCubit(
        GetBudgets(
          di<BudgetRepository>(),
          di<TransactionRepository>(),
          periods,
        ),
        di<BudgetRepository>(),
        di<TransactionRepository>(),
      ),
    )
    ..registerFactory(
      () => SyncCubit(di<TransactionRepository>(), monitor, clock),
    )
    ..registerFactory(
      () => DashboardBloc(
        GetDashboard(
          di<TransactionRepository>(),
          LedgerCalculator(zone),
          periods,
        ),
        di<TransactionRepository>(),
      ),
    )
    ..registerFactory(() => StatementBloc(di<TransactionRepository>(), periods))
    ..registerFactory(() => MarketCubit(di<MarketRepository>()))
    ..registerFactoryParam<TransactionDetailCubit, String, void>(
      (id, _) => TransactionDetailCubit(di<TransactionRepository>(), id),
    )
    ..registerFactoryParam<AssetPositionCubit, CryptoAsset, void>(
      (asset, _) => AssetPositionCubit(di<MarketRepository>(), asset),
    )
    ..registerFactoryParam<AssetHistoryCubit, CryptoAsset, void>(
      (asset, _) => AssetHistoryCubit(di<MarketRepository>(), asset),
    );
}

/// Sem interceptor de log: headers e corpos nunca são registrados.
Dio _dio(String baseUrl, {Map<String, String> headers = const {}}) => Dio(
  BaseOptions(
    baseUrl: baseUrl,
    headers: {'accept': 'application/json', ...headers},
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
    // Um redirecionamento poderia levar a chave a outro servidor.
    followRedirects: false,
  ),
);
