import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/time/period.dart';
import '../../transactions/domain/ledger.dart';
import '../../transactions/domain/transaction_repository.dart';
import '../domain/get_dashboard.dart';

/// Carrega o dashboard; sem [period], mantém o selecionado.
class DashboardRequested extends Equatable {
  const DashboardRequested([this.period]);

  final Period? period;

  @override
  List<Object?> get props => [period];
}

class DashboardState extends Equatable {
  const DashboardState({
    this.period = const LastDays(7),
    this.data,
    this.failure,
  });

  final Period period;

  /// `null` até a primeira sincronização.
  final Dashboard? data;
  final Failure? failure;

  @override
  List<Object?> get props => [period, data, failure];
}

class DashboardBloc extends Bloc<DashboardRequested, DashboardState> {
  DashboardBloc(this._getDashboard, TransactionRepository repository)
    : super(const DashboardState()) {
    on<DashboardRequested>(_load, transformer: restartable());
    _ledger = repository.watchMeta().listen(
      (_) => add(const DashboardRequested()),
    );
  }

  final GetDashboard _getDashboard;
  late final StreamSubscription<Result<LedgerMeta?>> _ledger;

  Future<void> _load(
    DashboardRequested event,
    Emitter<DashboardState> emit,
  ) async {
    final period = event.period ?? state.period;
    if (period != state.period) {
      emit(DashboardState(period: period, data: state.data));
    }
    final result = await _getDashboard(period);
    emit(
      result.fold(
        (data) => DashboardState(period: period, data: data),
        (failure) =>
            DashboardState(period: period, data: state.data, failure: failure),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _ledger.cancel();
    return super.close();
  }
}
