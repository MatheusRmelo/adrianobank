import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../core/result/cancel_signal.dart';
import '../../../core/result/result.dart';
import '../domain/asset_position.dart';
import '../domain/market.dart';
import '../domain/market_repository.dart';
import '../domain/portfolio.dart';

class MarketState extends Equatable {
  const MarketState({
    this.positions,
    this.quotes,
    this.isLoading = false,
    this.failure,
  });

  /// `null` até a primeira leitura do banco.
  final List<Position>? positions;
  final Cached<List<Quote>>? quotes;
  final bool isLoading;
  final Failure? failure;

  Portfolio? get portfolio {
    final held = positions;
    return held == null
        ? null
        : Portfolio.estimate(held, quotes?.value ?? const []);
  }

  MarketState copyWith({
    List<Position>? positions,
    Cached<List<Quote>>? quotes,
    bool? isLoading,
    Failure? Function()? failure,
  }) => MarketState(
    positions: positions ?? this.positions,
    quotes: quotes ?? this.quotes,
    isLoading: isLoading ?? this.isLoading,
    failure: failure == null ? this.failure : failure(),
  );

  @override
  List<Object?> get props => [positions, quotes, isLoading, failure];
}

class MarketCubit extends Cubit<MarketState> {
  MarketCubit(this._repository) : super(const MarketState()) {
    _positions = _repository.watchPositions().listen(
      (result) => emit(
        result.fold(
          (positions) => state.copyWith(positions: positions),
          (failure) => state.copyWith(failure: () => failure),
        ),
      ),
    );
  }

  final MarketRepository _repository;
  late final StreamSubscription<Result<List<Position>>> _positions;

  Future<void> load({bool force = false}) async {
    emit(state.copyWith(isLoading: true, failure: () => null));
    final result = await _repository.quotes(force: force);
    if (isClosed) return;
    emit(
      result.fold(
        (quotes) => state.copyWith(quotes: quotes, isLoading: false),
        (failure) => state.copyWith(isLoading: false, failure: () => failure),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _positions.cancel();
    return super.close();
  }
}

class AssetPositionState extends Equatable {
  const AssetPositionState({this.ledger, this.quote, this.failure});

  final AssetLedger? ledger;
  final Quote? quote;
  final Failure? failure;

  AssetPosition? get position => switch (ledger) {
    final ledger? => AssetPosition.of(ledger, quote),
    null => null,
  };

  @override
  List<Object?> get props => [ledger, quote, failure];
}

/// Posição em um ativo. Sem cotação, quantidade e custo continuam visíveis.
class AssetPositionCubit extends Cubit<AssetPositionState> {
  AssetPositionCubit(this._repository, this._asset)
    : super(const AssetPositionState()) {
    _ledger = _repository
        .watchAsset(_asset)
        .listen(
          (result) => emit(
            AssetPositionState(
              ledger: result.fold((value) => value, (_) => state.ledger),
              quote: state.quote,
              failure: result.failureOrNull,
            ),
          ),
        );
  }

  final MarketRepository _repository;
  final CryptoAsset _asset;
  late final StreamSubscription<Result<AssetLedger>> _ledger;

  Future<void> load() async {
    final result = await _repository.quotes(force: false);
    if (isClosed) return;
    final quotes = result.fold((cached) => cached.value, (_) => <Quote>[]);
    final quote = quotes.where((quote) => quote.asset == _asset).firstOrNull;
    emit(
      AssetPositionState(
        ledger: state.ledger,
        quote: quote ?? state.quote,
        failure: state.failure,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _ledger.cancel();
    return super.close();
  }
}

class AssetHistoryState extends Equatable {
  const AssetHistoryState({this.history, this.failure});

  final Cached<List<PricePoint>>? history;
  final Failure? failure;

  @override
  List<Object?> get props => [history, failure];
}

/// Ao fechar a tela, a requisição obsoleta é cancelada.
class AssetHistoryCubit extends Cubit<AssetHistoryState> {
  AssetHistoryCubit(this._repository, this._asset)
    : super(const AssetHistoryState());

  final MarketRepository _repository;
  final CryptoAsset _asset;
  final CancelSignal _cancel = CancelSignal();

  Future<void> load() async {
    emit(const AssetHistoryState());
    final result = await _repository.history(_asset, cancel: _cancel);
    if (isClosed) return;
    emit(
      result.fold(
        (history) => AssetHistoryState(history: history),
        (failure) => AssetHistoryState(failure: failure),
      ),
    );
  }

  @override
  Future<void> close() {
    _cancel.cancel();
    return super.close();
  }
}
