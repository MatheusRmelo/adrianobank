import 'dart:async';

import 'package:adrianobank/core/error/failure.dart';
import 'package:adrianobank/core/result/result.dart';
import 'package:adrianobank/core/time/period.dart';
import 'package:adrianobank/features/transactions/domain/ledger.dart';
import 'package:adrianobank/features/transactions/domain/transaction.dart';
import 'package:adrianobank/features/transactions/domain/transaction_filter.dart';
import 'package:adrianobank/features/transactions/domain/transaction_repository.dart';
import 'package:adrianobank/features/transactions/presentation/statement/statement_bloc.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

class _Call {
  _Call(this.filter, this.limit, this.range, this.after);

  final TransactionFilter filter;
  final int limit;
  final UtcRange? range;
  final PageCursor? after;
  final Completer<Result<TransactionPage>> completer = Completer();
}

/// Dublê manual: cada consulta fica pendente até o teste responder.
class _Repository implements TransactionRepository {
  final List<_Call> calls = [];
  final StreamController<Result<LedgerMeta?>> metas = StreamController();

  @override
  Stream<Result<LedgerMeta?>> watchMeta() => metas.stream;

  @override
  Future<Result<TransactionPage>> page({
    required TransactionFilter filter,
    required int limit,
    UtcRange? range,
    PageCursor? after,
  }) {
    final call = _Call(filter, limit, range, after);
    calls.add(call);
    return call.completer.future;
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Repository repository;
  late StatementBloc bloc;
  final cursor = PageCursor(DateTime.utc(2026, 11, 30), 'b');

  void reply(int call, List<String> ids, {PageCursor? next}) =>
      repository.calls[call].completer.complete(
        Ok(
          TransactionPage(
            items: [for (final id in ids) tx(id: id)],
            next: next,
          ),
        ),
      );

  void fail(int call) =>
      repository.calls[call].completer.complete(const Err(CacheFailure()));

  Iterable<String> visible() => bloc.state.items.map((t) => t.id);

  StatementFilterChanged only(TransactionType type) => StatementFilterChanged(
    types: {type},
    statuses: const {},
    period: const AllTime(),
  );

  void run(void Function(FakeAsync time) body) => fakeAsync((time) {
    // Criados aqui para que os timers pertençam à zona do fakeAsync.
    repository = _Repository();
    bloc = StatementBloc(
      repository,
      PeriodResolver(FakeClock(), const FakeZone()),
    );
    body(time);
    unawaited(bloc.close());
    time.flushMicrotasks();
  });

  void add(FakeAsync time, StatementEvent event) {
    bloc.add(event);
    time.flushMicrotasks();
  }

  void ready(FakeAsync time, {PageCursor? next}) {
    add(time, const StatementRefreshed());
    reply(0, ['a', 'b'], next: next);
    time.flushMicrotasks();
  }

  test('carrega a primeira página', () {
    run((time) {
      expect(bloc.state.status, StatementStatus.loading);
      ready(time, next: cursor);
      expect(bloc.state.status, StatementStatus.ready);
      expect(visible(), ['a', 'b']);
      expect(bloc.state.hasMore, isTrue);
      expect(repository.calls.single.limit, StatementBloc.pageSize);
    });
  });

  test('erro inicial e nova tentativa', () {
    run((time) {
      add(time, const StatementRefreshed());
      fail(0);
      time.flushMicrotasks();
      expect(bloc.state.status, StatementStatus.failure);
      add(time, const StatementRefreshed());
      reply(1, ['a']);
      time.flushMicrotasks();
      expect(bloc.state.status, StatementStatus.ready);
      expect(bloc.state.failure, isNull);
    });
  });

  test('erro ao atualizar mantém a lista', () {
    run((time) {
      ready(time);
      add(time, const StatementRefreshed());
      fail(1);
      time.flushMicrotasks();
      expect(bloc.state.status, StatementStatus.ready);
      expect(bloc.state.failure, const CacheFailure());
      expect(visible(), ['a', 'b']);
    });
  });

  test('busca espera 400 ms e usa só o último texto', () {
    run((time) {
      ready(time);
      add(time, const StatementQueryChanged('c'));
      time.elapse(const Duration(milliseconds: 399));
      add(time, const StatementQueryChanged('ca'));
      time.elapse(const Duration(milliseconds: 399));
      expect(repository.calls, hasLength(1));
      time.elapse(const Duration(milliseconds: 1));
      expect(repository.calls, hasLength(2));
      expect(repository.calls.last.filter.query, 'ca');
    });
  });

  test('busca igual à atual não consulta de novo', () {
    run((time) {
      ready(time);
      add(time, const StatementQueryChanged('   '));
      time.elapse(StatementBloc.debounce);
      expect(repository.calls, hasLength(1));
    });
  });

  test('filtros e busca se combinam', () {
    run((time) {
      ready(time);
      add(time, const StatementQueryChanged('cafe'));
      add(
        time,
        const StatementFilterChanged(
          types: {TransactionType.debit},
          statuses: {TransactionStatus.pending},
          period: LastDays(7),
        ),
      );
      time.elapse(StatementBloc.debounce);
      final filter = repository.calls.last.filter;
      expect(filter.query, 'cafe');
      expect(filter.types, {TransactionType.debit});
      expect(filter.statuses, {TransactionStatus.pending});
      expect(
        repository.calls.last.range,
        UtcRange(DateTime.utc(2026, 11, 24, 3), DateTime.utc(2026, 12, 1, 3)),
      );
    });
  });

  test('atalho troca todos os filtros e cancela a busca em espera', () {
    run((time) {
      ready(time);
      add(time, const StatementQueryChanged('antiga'));
      add(
        time,
        const StatementFilterReplaced(
          TransactionFilter(
            categories: {TransactionCategory.food},
            query: '  nova ',
          ),
        ),
      );
      time.elapse(StatementBloc.debounce * 2);
      expect(repository.calls, hasLength(2));
      expect(repository.calls.last.filter.query, 'nova');
      expect(repository.calls.last.filter.categories, {
        TransactionCategory.food,
      });
    });
  });

  test('próxima página acumula e o pedido duplicado é ignorado', () {
    run((time) {
      ready(time, next: cursor);
      add(time, const StatementNextPageRequested());
      add(time, const StatementNextPageRequested());
      expect(repository.calls, hasLength(2));
      expect(repository.calls[1].after, cursor);
      expect(bloc.state.isLoadingMore, isTrue);
      reply(1, ['c']);
      time.flushMicrotasks();
      expect(visible(), ['a', 'b', 'c']);
      expect(bloc.state.hasMore, isFalse);
      add(time, const StatementNextPageRequested());
      expect(repository.calls, hasLength(2));
    });
  });

  test('erro na próxima página mantém a lista e permite repetir', () {
    run((time) {
      ready(time, next: cursor);
      add(time, const StatementNextPageRequested());
      fail(1);
      time.flushMicrotasks();
      expect(bloc.state.pageFailure, const CacheFailure());
      expect(visible(), ['a', 'b']);
      add(time, const StatementNextPageRequested());
      expect(bloc.state.pageFailure, isNull);
      expect(repository.calls.last.after, cursor);
    });
  });

  test('página antiga não entra na lista do filtro novo', () {
    run((time) {
      ready(time, next: cursor);
      add(time, const StatementNextPageRequested());
      add(time, only(TransactionType.credit));
      reply(2, ['novo']);
      time.flushMicrotasks();
      reply(1, ['velho']);
      time.flushMicrotasks();
      expect(visible(), ['novo']);
      expect(bloc.state.isLoadingMore, isFalse);
    });
  });

  test('resposta lenta de filtro antigo é descartada', () {
    run((time) {
      ready(time);
      add(time, only(TransactionType.credit));
      add(time, only(TransactionType.debit));
      reply(2, ['debito']);
      time.flushMicrotasks();
      reply(1, ['credito']);
      time.flushMicrotasks();
      expect(visible(), ['debito']);
      expect(bloc.state.filter.types, {TransactionType.debit});
    });
  });

  test('sincronização recarrega tudo que estava visível', () {
    run((time) {
      add(time, const StatementRefreshed());
      reply(0, [for (var i = 0; i < 45; i++) 't$i']);
      time.flushMicrotasks();
      repository.metas.add(
        Ok(
          LedgerMeta(
            openingBalance: tx().amount,
            syncedAt: DateTime.utc(2026),
            inconsistentItems: 0,
          ),
        ),
      );
      time.flushMicrotasks();
      expect(repository.calls.last.limit, 45);
      reply(1, ['a']);
      time.flushMicrotasks();
      expect(bloc.state.hasLedger, isTrue);
    });
  });
}
