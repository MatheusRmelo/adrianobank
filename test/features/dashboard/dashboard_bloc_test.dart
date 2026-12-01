import 'dart:async';

import 'package:adrianobank/core/error/failure.dart';
import 'package:adrianobank/core/money/money.dart';
import 'package:adrianobank/core/result/result.dart';
import 'package:adrianobank/core/time/period.dart';
import 'package:adrianobank/features/dashboard/domain/get_dashboard.dart';
import 'package:adrianobank/features/dashboard/presentation/dashboard_bloc.dart';
import 'package:adrianobank/features/transactions/domain/ledger.dart';
import 'package:adrianobank/features/transactions/domain/ledger_calculator.dart';
import 'package:adrianobank/features/transactions/domain/transaction_repository.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fakes.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockTransactions repository;
  late StreamController<Result<LedgerMeta?>> metas;

  setUpAll(registerFallbacks);
  setUp(() {
    repository = MockTransactions();
    metas = StreamController();
    when(repository.watchMeta).thenAnswer((_) => metas.stream);
  });

  void answer(Result<LedgerSnapshot?> result) =>
      when(() => repository.snapshot(any(), recent: any(named: 'recent')))
          .thenAnswer((_) async => result);

  LedgerSnapshot snapshot() => LedgerSnapshot(
    meta: testMeta,
    sums: const [],
    inRange: [tx(cents: 300)],
    recent: [tx()],
  );

  DashboardBloc build() => DashboardBloc(
    GetDashboard(
      repository,
      const LedgerCalculator(FakeZone()),
      PeriodResolver(FakeClock(), const FakeZone()),
    ),
    repository,
  );

  blocTest<DashboardBloc, DashboardState>(
    'nunca sincronizado não tem dados',
    setUp: () => answer(const Ok(null)),
    build: build,
    act: (bloc) => bloc.add(const DashboardRequested()),
    verify: (bloc) => expect(bloc.state, const DashboardState()),
  );

  blocTest<DashboardBloc, DashboardState>(
    'mudança no banco recarrega',
    setUp: () => answer(Ok(snapshot())),
    build: build,
    act: (_) => metas.add(Ok(testMeta)),
    wait: Duration.zero,
    verify: (bloc) {
      expect(bloc.state.data!.balance.available, const Money(100000));
      expect(bloc.state.data!.summary.expense, const Money(300));
    },
  );

  blocTest<DashboardBloc, DashboardState>(
    'trocar o período mantém os dados durante a carga',
    setUp: () => answer(Ok(snapshot())),
    build: build,
    act: (bloc) async {
      bloc.add(const DashboardRequested());
      await pumpEventQueue();
      bloc.add(const DashboardRequested(LastDays(30)));
    },
    verify: (bloc) {
      expect(bloc.state.period, const LastDays(30));
      expect(bloc.state.data!.summary.buckets, hasLength(30));
    },
  );

  blocTest<DashboardBloc, DashboardState>(
    'sem limite de período usa o intervalo máximo',
    setUp: () => answer(Ok(snapshot())),
    build: build,
    act: (bloc) => bloc.add(const DashboardRequested(AllTime())),
    verify: (bloc) => expect(
      bloc.state.data!.summary.buckets,
      hasLength((CustomPeriod.maxDays + 6) ~/ 7),
    ),
  );

  blocTest<DashboardBloc, DashboardState>(
    'falha preserva o último dado',
    setUp: () => answer(Ok(snapshot())),
    build: build,
    act: (bloc) async {
      bloc.add(const DashboardRequested());
      await pumpEventQueue();
      answer(const Err(CacheFailure()));
      bloc.add(const DashboardRequested());
    },
    verify: (bloc) {
      expect(bloc.state.failure, const CacheFailure());
      expect(bloc.state.data, isNotNull);
    },
  );

  test('resposta de período antigo é descartada', () async {
    final slow = Completer<Result<LedgerSnapshot?>>();
    var calls = 0;
    when(() => repository.snapshot(any(), recent: any(named: 'recent')))
        .thenAnswer(
          (_) => ++calls == 1 ? slow.future : Future.value(Ok(snapshot())),
        );
    final bloc = build()..add(const DashboardRequested(LastDays(90)));
    await pumpEventQueue();
    bloc.add(const DashboardRequested(LastDays(30)));
    await pumpEventQueue();
    slow.complete(Ok(snapshot()));
    await pumpEventQueue();
    expect(bloc.state.data!.summary.buckets, hasLength(30));
    await bloc.close();
  });
}
