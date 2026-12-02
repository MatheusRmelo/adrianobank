import 'package:flutter/widgets.dart';

import '../../../core/widgets/app_icons.dart';
import '../domain/transaction.dart';
import '../../../l10n/l10n.dart';

extension TransactionTypeLabel on TransactionType {
  String labelIn(L10n l10n) => switch (this) {
    TransactionType.credit => l10n.typeCredit,
    TransactionType.debit => l10n.typeDebit,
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

  String labelIn(L10n l10n) => switch (this) {
    TransactionStatus.completed => l10n.statusCompleted,
    TransactionStatus.pending => l10n.statusPending,
    TransactionStatus.failed => l10n.statusFailed,
    TransactionStatus.refunded => l10n.statusRefunded,
    TransactionStatus.unknown => l10n.statusUnknown,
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
  String labelIn(L10n l10n) => switch (this) {
    TransactionCategory.salary => l10n.categorySalary,
    TransactionCategory.transfer => l10n.categoryTransfer,
    TransactionCategory.food => l10n.categoryFood,
    TransactionCategory.transport => l10n.categoryTransport,
    TransactionCategory.home => l10n.categoryHome,
    TransactionCategory.leisure => l10n.categoryLeisure,
    TransactionCategory.health => l10n.categoryHealth,
    TransactionCategory.crypto => l10n.categoryCrypto,
    TransactionCategory.other => l10n.categoryOther,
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
String statusExplanation(L10n l10n, Transaction tx) =>
    switch ((tx.type, tx.status)) {
      (TransactionType.credit, TransactionStatus.completed) =>
        l10n.explainCreditCompleted,
      (TransactionType.debit, TransactionStatus.completed) =>
        l10n.explainDebitCompleted,
      (TransactionType.credit, TransactionStatus.pending) =>
        l10n.explainCreditPending,
      (TransactionType.debit, TransactionStatus.pending) =>
        l10n.explainDebitPending,
      (_, TransactionStatus.failed) => l10n.explainFailed,
      (_, TransactionStatus.refunded) => l10n.explainRefunded,
      (_, TransactionStatus.unknown) => l10n.explainUnknown,
    };

String methodLabel(L10n l10n, String method) => switch (method) {
  'pix' => l10n.methodPix,
  'ted' => l10n.methodTed,
  'boleto' => l10n.methodBoleto,
  'debito' => l10n.methodDebit,
  'credito' => l10n.methodCredit,
  'saldo' => l10n.methodBalance,
  _ => l10n.methodOther,
};
