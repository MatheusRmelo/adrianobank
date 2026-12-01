import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/network/connectivity.dart';
import '../../../../core/result/result.dart';
import '../../../../core/time/clock.dart';
import '../../domain/ledger.dart';
import '../../domain/transaction_repository.dart';

class SyncState extends Equatable {
  const SyncState({
    this.isSyncing = false,
    this.isOnline = true,
    this.meta,
    this.failure,
  });

  final bool isSyncing;
  final bool isOnline;
  final LedgerMeta? meta;
  final Failure? failure;

  SyncState copyWith({
    bool? isSyncing,
    bool? isOnline,
    LedgerMeta? meta,
    Failure? Function()? failure,
  }) => SyncState(
    isSyncing: isSyncing ?? this.isSyncing,
    isOnline: isOnline ?? this.isOnline,
    meta: meta ?? this.meta,
    failure: failure == null ? this.failure : failure(),
  );

  @override
  List<Object?> get props => [isSyncing, isOnline, meta, failure];
}

/// Sincronização, conexão e idade dos dados.
class SyncCubit extends Cubit<SyncState> {
  SyncCubit(this._repository, this._connectivity, this._clock)
    : super(const SyncState());

  static const maxAge = Duration(minutes: 5);

  final TransactionRepository _repository;
  final ConnectivityMonitor _connectivity;
  final Clock _clock;

  StreamSubscription<Result<LedgerMeta?>>? _meta;
  StreamSubscription<bool>? _network;

  Future<void> start() async {
    _meta = _repository.watchMeta().listen((result) {
      if (result case Ok(value: final meta?)) emit(state.copyWith(meta: meta));
    });
    _network = _connectivity.watch().listen((online) {
      final reconnected = online && !state.isOnline;
      emit(state.copyWith(isOnline: online));
      if (reconnected) unawaited(refresh());
    });
    final online = await _connectivity.isOnline();
    if (isClosed) return;
    emit(state.copyWith(isOnline: online));
    await refresh();
  }

  Future<void> refresh() async {
    if (isClosed) return;
    emit(state.copyWith(isSyncing: true));
    final result = await _repository.sync();
    if (isClosed) return;
    emit(state.copyWith(isSyncing: false, failure: () => result.failureOrNull));
  }

  /// Ao voltar ao app: evita nova chamada se os dados são recentes.
  Future<void> refreshIfStale() async {
    final syncedAt = state.meta?.syncedAt;
    final now = _clock.nowUtc();
    final fresh =
        state.failure == null &&
        syncedAt != null &&
        !now.isBefore(syncedAt) &&
        now.difference(syncedAt) < maxAge;
    if (!fresh) await refresh();
  }

  @override
  Future<void> close() async {
    await _meta?.cancel();
    await _network?.cancel();
    return super.close();
  }
}
