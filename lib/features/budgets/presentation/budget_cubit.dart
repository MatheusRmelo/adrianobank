import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../core/money/money.dart';
import '../../../core/result/result.dart';
import '../../transactions/domain/ledger.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/domain/transaction_repository.dart';
import '../domain/budget.dart';
import '../domain/budget_repository.dart';
import '../domain/get_budgets.dart';

class BudgetState extends Equatable {
  const BudgetState({this.items, this.failure});

  /// `null` até a primeira leitura.
  final List<BudgetStatus>? items;
  final Failure? failure;

  List<BudgetStatus> get alerts => [
    for (final item in items ?? const <BudgetStatus>[])
      if (item.level != BudgetLevel.ok) item,
  ];

  BudgetStatus? of(TransactionCategory category) =>
      items?.where((item) => item.category == category).firstOrNull;

  @override
  List<Object?> get props => [items, failure];
}

class BudgetCubit extends Cubit<BudgetState> {
  BudgetCubit(
    this._getBudgets,
    this._repository,
    TransactionRepository transactions,
  ) : super(const BudgetState()) {
    _ledger = transactions.watchMeta().listen((_) => unawaited(refresh()));
  }

  final GetBudgets _getBudgets;
  final BudgetRepository _repository;
  late final StreamSubscription<Result<LedgerMeta?>> _ledger;

  /// Só a leitura mais recente pode atualizar a tela.
  int _generation = 0;

  Future<void> refresh() async {
    final generation = ++_generation;
    final result = await _getBudgets();
    if (isClosed || generation != _generation) return;
    emit(
      result.fold(
        (items) => BudgetState(items: items),
        (failure) => BudgetState(items: state.items, failure: failure),
      ),
    );
  }

  /// [limit] nulo remove. Devolve a falha, se houver.
  Future<Failure?> setLimit(TransactionCategory category, Money? limit) async {
    if (limit != null &&
        (!BudgetRules.isValid(limit) ||
            !BudgetRules.categories.contains(category))) {
      return const InvalidDataFailure();
    }
    // Relê antes de gravar: uma falha de leitura não pode apagar os demais.
    final current = await _repository.load();
    final limits = current.fold((value) => value, (_) => null);
    if (limits == null) return current.failureOrNull;
    final saved = await _repository.save({
      for (final entry in limits.entries)
        if (entry.key != category) entry.key: entry.value,
      category: ?limit,
    });
    if (!isClosed) await refresh();
    return saved.failureOrNull;
  }

  @override
  Future<void> close() async {
    await _ledger.cancel();
    return super.close();
  }
}
