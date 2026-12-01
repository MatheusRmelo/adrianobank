import 'package:adrianobank/core/money/money.dart';
import 'package:adrianobank/features/transactions/data/ledger_dtos.dart';
import 'package:adrianobank/features/transactions/domain/transaction.dart';

RemoteLedger ledger(
  List<Transaction> transactions, {
  int opening = 0,
  int inconsistent = 0,
  List<PositionDto> positions = const [],
}) => RemoteLedger(
  openingBalance: Money(opening),
  transactions: transactions,
  positions: positions,
  inconsistentItems: inconsistent,
);
