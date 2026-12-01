import 'dart:convert';

import '../../../core/money/money.dart';
import '../../../core/result/guard.dart';
import '../../../core/result/result.dart';
import '../../../core/storage/secure_store.dart';
import '../../transactions/domain/transaction.dart';
import '../domain/budget.dart';
import '../domain/budget_repository.dart';

/// Fora do banco de propósito: ele é cache e pode ser recriado, mas os
/// limites foram digitados pela pessoa e não podem ser perdidos.
class SecureBudgetRepository implements BudgetRepository {
  const SecureBudgetRepository(this._store);

  static const _key = 'category_limits';

  final SecureStore _store;

  @override
  Future<Result<Map<TransactionCategory, Money>>> load() =>
      guardCache(() async => _parse(await _store.read(_key)));

  @override
  Future<Result<void>> save(Map<TransactionCategory, Money> limits) =>
      guardCache(
        () => _store.write(
          _key,
          jsonEncode({
            for (final entry in limits.entries)
              entry.key.name: entry.value.cents,
          }),
        ),
      );

  /// Entradas inválidas são ignoradas; as demais continuam valendo.
  Map<TransactionCategory, Money> _parse(String? raw) {
    if (raw == null) return const {};
    final Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException {
      return const {};
    }
    if (json is! Map<String, Object?>) return const {};
    final byName = TransactionCategory.values.asNameMap();
    return {
      for (final entry in json.entries)
        if ((byName[entry.key], entry.value)
            case (final category?, final int cents)
            when BudgetRules.isValid(Money(cents)))
          category: Money(cents),
    };
  }
}
