import 'dart:async';

import 'package:adrianobank/core/error/failure.dart';
import 'package:adrianobank/core/result/result.dart';
import 'package:adrianobank/features/transactions/domain/ledger.dart';
import 'package:adrianobank/features/transactions/presentation/sync/sync_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/fakes.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockTransactions repository;
  late FakeConnectivity connectivity;
  late FakeClock clock;

  setUp(() {
    repository = MockTransactions();
    connectivity = FakeConnectivity();
    clock = FakeClock();
    when(repository.watchMeta)
        .thenAnswer((_) => Stream.value(Ok<LedgerMeta?>(testMeta)));
    when(repository.sync).thenAnswer((_) async => Ok(testMeta));
  });

  SyncCubit build() => SyncCubit(repository, connectivity, clock);

  blocTest<SyncCubit, SyncState>(
    'inicia, sincroniza e expõe a data dos dados',
    build: build,
    act: (cubit) => cubit.start(),
    verify: (cubit) {
      expect(cubit.state, SyncState(meta: testMeta));
    },
  );

  blocTest<SyncCubit, SyncState>(
    'falha mantém os metadados conhecidos',
    build: build,
    setUp: () =>
        when(repository.sync)
            .thenAnswer((_) async => const Err(ServerFailure())),
    act: (cubit) => cubit.start(),
    verify: (cubit) {
      expect(cubit.state.failure, const ServerFailure());
      expect(cubit.state.meta, testMeta);
      expect(cubit.state.isSyncing, isFalse);
    },
  );

  blocTest<SyncCubit, SyncState>(
    'sucesso limpa a falha anterior',
    build: build,
    seed: () => const SyncState(failure: NetworkFailure()),
    act: (cubit) => cubit.refresh(),
    expect: () => const [
      SyncState(isSyncing: true, failure: NetworkFailure()),
      SyncState(),
    ],
  );

  blocTest<SyncCubit, SyncState>(
    'reconexão dispara sincronização; queda não',
    build: build,
    act: (cubit) async {
      await cubit.start();
      connectivity.changes.add(false);
      await pumpEventQueue();
      verify(repository.sync).called(1);
      connectivity.changes.add(true);
      await pumpEventQueue();
      verify(repository.sync).called(1);
    },
  );

  blocTest<SyncCubit, SyncState>(
    'refreshIfStale respeita a idade dos dados',
    build: build,
    seed: () => SyncState(meta: testMeta),
    act: (cubit) async {
      clock.now = testMeta.syncedAt.add(const Duration(minutes: 4));
      await cubit.refreshIfStale();
      verifyNever(repository.sync);
      clock.now = testMeta.syncedAt.add(SyncCubit.maxAge);
      await cubit.refreshIfStale();
      verify(repository.sync).called(1);
    },
  );

  test('não emite depois de fechado', () async {
    final gate = Completer<Result<LedgerMeta>>();
    when(repository.sync).thenAnswer((_) => gate.future);
    final cubit = build();
    final pending = cubit.refresh();
    await cubit.close();
    gate.complete(Ok(testMeta));
    await pending;
    await cubit.refresh();
  });
}
