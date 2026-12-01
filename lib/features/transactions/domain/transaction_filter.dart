import 'package:equatable/equatable.dart';

import '../../../core/time/period.dart';
import 'transaction.dart';

class TransactionFilter extends Equatable {
  const TransactionFilter({
    this.types = const {},
    this.statuses = const {},
    this.categories = const {},
    this.period = const AllTime(),
    this.query = '',
  });

  static const maxQueryLength = 80;

  /// Conjunto vazio significa "todos".
  final Set<TransactionType> types;
  final Set<TransactionStatus> statuses;
  final Set<TransactionCategory> categories;
  final Period period;
  final String query;

  bool get isActive =>
      types.isNotEmpty ||
      statuses.isNotEmpty ||
      categories.isNotEmpty ||
      period is! AllTime ||
      query.isNotEmpty;

  TransactionFilter copyWith({
    Set<TransactionType>? types,
    Set<TransactionStatus>? statuses,
    Set<TransactionCategory>? categories,
    Period? period,
    String? query,
  }) => TransactionFilter(
    types: types ?? this.types,
    statuses: statuses ?? this.statuses,
    categories: categories ?? this.categories,
    period: period ?? this.period,
    query: query == null ? this.query : sanitizeQuery(query),
  );

  /// Remove caracteres de controle, espaços repetidos e limita o tamanho.
  static String sanitizeQuery(String raw) {
    final clean = raw
        .replaceAll(RegExp(r'[\x00-\x1F\x7F]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return clean.length <= maxQueryLength
        ? clean
        : clean.substring(0, maxQueryLength);
  }

  @override
  List<Object?> get props => [types, statuses, categories, period, query];
}
