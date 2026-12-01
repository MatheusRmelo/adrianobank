import 'package:material_ui/material_ui.dart';

import '../domain/transaction.dart';

extension TransactionTypeLabel on TransactionType {
  String get label => switch (this) {
    TransactionType.credit => 'Entrada',
    TransactionType.debit => 'Saída',
  };

  IconData get icon => switch (this) {
    TransactionType.credit => Icons.south_west,
    TransactionType.debit => Icons.north_east,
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
    TransactionStatus.completed => Icons.check_circle_outline,
    TransactionStatus.pending => Icons.schedule,
    TransactionStatus.failed => Icons.cancel_outlined,
    TransactionStatus.refunded => Icons.undo,
    TransactionStatus.unknown => Icons.help_outline,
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

String methodLabel(String method) => switch (method) {
  'pix' => 'Pix',
  'ted' => 'TED',
  'boleto' => 'Boleto',
  'debito' => 'Cartão de débito',
  'credito' => 'Cartão de crédito',
  'saldo' => 'Saldo em conta',
  _ => 'Outro',
};
