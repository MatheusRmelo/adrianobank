import 'package:flutter/widgets.dart';

import '../../../core/widgets/app_icons.dart';
import '../domain/transaction.dart';

extension TransactionTypeLabel on TransactionType {
  String get label => switch (this) {
    TransactionType.credit => 'Entrada',
    TransactionType.debit => 'Saída',
  };

  IconData get icon => switch (this) {
    TransactionType.credit => AppIcons.income,
    TransactionType.debit => AppIcons.expense,
  };
}

extension TransactionStatusLabel on TransactionStatus {
  /// Não movimentou dinheiro: o valor aparece riscado.
  bool get isVoid =>
      this == TransactionStatus.failed || this == TransactionStatus.refunded;

  String get label => switch (this) {
    TransactionStatus.completed => 'Concluída',
    TransactionStatus.pending => 'Pendente',
    TransactionStatus.failed => 'Falha',
    TransactionStatus.refunded => 'Estornada',
    TransactionStatus.unknown => 'Em análise',
  };

  IconData get icon => switch (this) {
    TransactionStatus.completed => AppIcons.done,
    TransactionStatus.pending => AppIcons.pending,
    TransactionStatus.failed => AppIcons.failed,
    TransactionStatus.refunded => AppIcons.refunded,
    TransactionStatus.unknown => AppIcons.unknown,
  };
}

extension TransactionCategoryLabel on TransactionCategory {
  String get label => switch (this) {
    TransactionCategory.salary => 'Salário',
    TransactionCategory.transfer => 'Transferência',
    TransactionCategory.food => 'Alimentação',
    TransactionCategory.transport => 'Transporte',
    TransactionCategory.home => 'Moradia',
    TransactionCategory.leisure => 'Lazer',
    TransactionCategory.health => 'Saúde',
    TransactionCategory.crypto => 'Cripto',
    TransactionCategory.other => 'Outros',
  };
}

extension TransactionCategoryIcon on TransactionCategory {
  IconData get icon => switch (this) {
    TransactionCategory.salary => AppIcons.salary,
    TransactionCategory.transfer => AppIcons.transfer,
    TransactionCategory.food => AppIcons.food,
    TransactionCategory.transport => AppIcons.transport,
    TransactionCategory.home => AppIcons.home,
    TransactionCategory.leisure => AppIcons.leisure,
    TransactionCategory.health => AppIcons.health,
    TransactionCategory.crypto => AppIcons.crypto,
    TransactionCategory.other => AppIcons.other,
  };
}

/// O que o status significa para o saldo, em linguagem simples.
String statusExplanation(Transaction tx) => switch ((tx.type, tx.status)) {
  (TransactionType.credit, TransactionStatus.completed) =>
    'O valor entrou no seu saldo.',
  (TransactionType.debit, TransactionStatus.completed) =>
    'O valor saiu do seu saldo.',
  (TransactionType.credit, TransactionStatus.pending) =>
    'O valor ainda não entrou no seu saldo.',
  (TransactionType.debit, TransactionStatus.pending) =>
    'O valor já está reservado no seu saldo.',
  (_, TransactionStatus.failed) =>
    'A transação não foi concluída. Seu saldo não mudou.',
  (_, TransactionStatus.refunded) =>
    'O valor foi estornado. Seu saldo não mudou.',
  (_, TransactionStatus.unknown) =>
    'Ainda não sabemos o resultado. Seu saldo não mudou.',
};

String methodLabel(String method) => switch (method) {
  'pix' => 'Pix',
  'ted' => 'TED',
  'boleto' => 'Boleto',
  'debito' => 'Cartão de débito',
  'credito' => 'Cartão de crédito',
  'saldo' => 'Saldo em conta',
  _ => 'Outro',
};
