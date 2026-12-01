import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../domain/transaction.dart';
import '../../domain/transaction_repository.dart';

sealed class TransactionDetailState extends Equatable {
  const TransactionDetailState();

  @override
  List<Object?> get props => const [];
}

class DetailLoading extends TransactionDetailState {
  const DetailLoading();
}

class DetailNotFound extends TransactionDetailState {
  const DetailNotFound();
}

class DetailFailure extends TransactionDetailState {
  const DetailFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

class DetailReady extends TransactionDetailState {
  const DetailReady(this.transaction);

  final Transaction transaction;

  @override
  List<Object?> get props => [transaction];
}

/// Observa o banco: se o status mudar na sincronização, a tela acompanha.
class TransactionDetailCubit extends Cubit<TransactionDetailState> {
  TransactionDetailCubit(this._repository, this._id)
    : super(const DetailLoading()) {
    load();
  }

  static final _validId = RegExp(r'^[A-Za-z0-9_-]{1,64}$');

  final TransactionRepository _repository;
  final String _id;
  StreamSubscription<Result<Transaction?>>? _subscription;

  void load() {
    // O id vem da rota e pode ter sido digitado.
    if (!_validId.hasMatch(_id)) {
      emit(const DetailNotFound());
      return;
    }
    unawaited(_subscription?.cancel());
    emit(const DetailLoading());
    _subscription = _repository
        .watchById(_id)
        .listen(
          (result) => emit(
            result.fold(
              (item) =>
                  item == null ? const DetailNotFound() : DetailReady(item),
              DetailFailure.new,
            ),
          ),
        );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
