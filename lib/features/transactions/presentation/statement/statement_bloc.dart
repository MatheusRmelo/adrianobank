import 'dart:async';
import 'dart:math';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../core/time/period.dart';
import '../../domain/ledger.dart';
import '../../domain/transaction.dart';
import '../../domain/transaction_filter.dart';
import '../../domain/transaction_repository.dart';

sealed class StatementEvent extends Equatable {
  const StatementEvent();

  @override
  List<Object?> get props => const [];
}

/// Recarrega o que já estava visível, com os filtros atuais.
class StatementRefreshed extends StatementEvent {
  const StatementRefreshed();
}

/// Substitui todos os filtros, inclusive a busca. Usado pelos atalhos.
class StatementFilterReplaced extends StatementEvent {
  const StatementFilterReplaced(this.filter);

  final TransactionFilter filter;

  @override
  List<Object?> get props => [filter];
}

class StatementFilterChanged extends StatementEvent {
  const StatementFilterChanged({
    required this.types,
    required this.statuses,
    required this.period,
    this.categories = const {},
  });

  final Set<TransactionType> types;
  final Set<TransactionStatus> statuses;
  final Set<TransactionCategory> categories;
  final Period period;

  @override
  List<Object?> get props => [types, statuses, categories, period];
}

class StatementQueryChanged extends StatementEvent {
  const StatementQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class StatementNextPageRequested extends StatementEvent {
  const StatementNextPageRequested();
}

enum StatementStatus { loading, ready, failure }

class StatementState extends Equatable {
  const StatementState({
    this.status = StatementStatus.loading,
    this.filter = const TransactionFilter(),
    this.items = const [],
    this.next,
    this.hasLedger = false,
    this.isLoadingMore = false,
    this.failure,
    this.pageFailure,
  });

  final StatementStatus status;
  final TransactionFilter filter;
  final List<Transaction> items;
  final PageCursor? next;

  /// `false` até a primeira sincronização.
  final bool hasLedger;
  final bool isLoadingMore;
  final Failure? failure;

  /// Falha só da próxima página: o que já carregou continua na tela.
  final Failure? pageFailure;

  bool get hasMore => next != null;

  StatementState copyWith({
    StatementStatus? status,
    TransactionFilter? filter,
    List<Transaction>? items,
    PageCursor? Function()? next,
    bool? hasLedger,
    bool? isLoadingMore,
    Failure? Function()? failure,
    Failure? Function()? pageFailure,
  }) => StatementState(
    status: status ?? this.status,
    filter: filter ?? this.filter,
    items: items ?? this.items,
    next: next == null ? this.next : next(),
    hasLedger: hasLedger ?? this.hasLedger,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    failure: failure == null ? this.failure : failure(),
    pageFailure: pageFailure == null ? this.pageFailure : pageFailure(),
  );

  @override
  List<Object?> get props => [
    status,
    filter,
    items,
    next,
    hasLedger,
    isLoadingMore,
    failure,
    pageFailure,
  ];
}

class StatementBloc extends Bloc<StatementEvent, StatementState> {
  StatementBloc(this._repository, this._periods)
    : super(const StatementState()) {
    on<StatementRefreshed>(_onRefreshed, transformer: restartable());
    on<StatementFilterChanged>(_onFilter, transformer: restartable());
    on<StatementFilterReplaced>(_onReplaced, transformer: restartable());
    on<StatementQueryChanged>(_onQuery, transformer: restartable());
    on<StatementNextPageRequested>(_onNextPage, transformer: droppable());
    _ledger = _repository.watchMeta().listen((result) {
      _hasLedger = result.fold((meta) => meta != null, (_) => _hasLedger);
      add(const StatementRefreshed());
    });
  }

  static const pageSize = 30;
  static const debounce = Duration(milliseconds: 400);

  final TransactionRepository _repository;
  final PeriodResolver _periods;
  late final StreamSubscription<Result<LedgerMeta?>> _ledger;

  bool _hasLedger = false;

  /// Cada tipo de evento tem sua fila; a geração descarta respostas de uma
  /// consulta que outro evento já substituiu.
  int _generation = 0;

  /// Um atalho invalida a busca que ainda aguardava o debounce.
  int _queryTicket = 0;

  Future<void> _onRefreshed(
    StatementRefreshed event,
    Emitter<StatementState> emit,
  ) => _reload(emit, limit: max(pageSize, state.items.length));

  Future<void> _onFilter(
    StatementFilterChanged event,
    Emitter<StatementState> emit,
  ) => _apply(
    emit,
    state.filter.copyWith(
      types: Set.unmodifiable(event.types),
      statuses: Set.unmodifiable(event.statuses),
      categories: Set.unmodifiable(event.categories),
      period: event.period,
    ),
  );

  Future<void> _onReplaced(
    StatementFilterReplaced event,
    Emitter<StatementState> emit,
  ) {
    _queryTicket++;
    return _apply(emit, event.filter.copyWith(query: event.filter.query));
  }

  Future<void> _onQuery(
    StatementQueryChanged event,
    Emitter<StatementState> emit,
  ) async {
    // restartable() cancela esta espera a cada nova tecla.
    final ticket = ++_queryTicket;
    await Future<void>.delayed(debounce);
    if (emit.isDone || ticket != _queryTicket) return;
    await _apply(emit, state.filter.copyWith(query: event.query));
  }

  Future<void> _apply(
    Emitter<StatementState> emit,
    TransactionFilter filter,
  ) async {
    if (filter == state.filter) return;
    emit(StatementState(filter: filter, hasLedger: state.hasLedger));
    await _reload(emit, limit: pageSize);
  }

  Future<void> _reload(
    Emitter<StatementState> emit, {
    required int limit,
  }) async {
    final generation = ++_generation;
    final filter = state.filter;
    final result = await _repository.page(
      filter: filter,
      range: _periods.range(filter.period),
      limit: limit,
    );
    if (generation != _generation) return;
    emit(
      result.fold(
        (page) => StatementState(
          status: StatementStatus.ready,
          filter: filter,
          items: page.items,
          next: page.next,
          hasLedger: _hasLedger,
        ),
        (failure) => state.copyWith(
          status: state.items.isEmpty ? StatementStatus.failure : null,
          isLoadingMore: false,
          failure: () => failure,
        ),
      ),
    );
  }

  Future<void> _onNextPage(
    StatementNextPageRequested event,
    Emitter<StatementState> emit,
  ) async {
    final cursor = state.next;
    if (cursor == null || state.status != StatementStatus.ready) return;
    final generation = _generation;
    emit(state.copyWith(isLoadingMore: true, pageFailure: () => null));
    final result = await _repository.page(
      filter: state.filter,
      range: _periods.range(state.filter.period),
      limit: pageSize,
      after: cursor,
    );
    if (generation != _generation) return;
    emit(
      result.fold(
        (page) => state.copyWith(
          items: [...state.items, ...page.items],
          next: () => page.next,
          isLoadingMore: false,
        ),
        (failure) =>
            state.copyWith(isLoadingMore: false, pageFailure: () => failure),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _ledger.cancel();
    return super.close();
  }
}
