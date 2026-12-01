import 'package:material_ui/material_ui.dart';

import '../../../../core/format/formatters.dart';
import '../../../../core/time/period.dart';
import '../../../../core/widgets/app_theme.dart';
import '../../../../core/widgets/period_picker.dart';
import '../../domain/transaction.dart';
import '../../domain/transaction_filter.dart';
import '../transaction_labels.dart';
import 'statement_bloc.dart';

/// Folha de filtros. Só aplica ao confirmar, para não consultar a cada toque.
class StatementFilters extends StatefulWidget {
  const StatementFilters({
    required this.filter,
    required this.periods,
    required this.formatters,
    super.key,
  });

  final TransactionFilter filter;
  final PeriodResolver periods;
  final Formatters formatters;

  @override
  State<StatementFilters> createState() => _StatementFiltersState();
}

class _StatementFiltersState extends State<StatementFilters> {
  late Set<TransactionType> _types = widget.filter.types;
  late Set<TransactionStatus> _statuses = widget.filter.statuses;
  late Period _period = widget.filter.period;

  Set<T> _toggle<T>(Set<T> current, T value) => current.contains(value)
      ? current.difference({value})
      : current.union({value});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Title('Tipo'),
        Wrap(
          spacing: 8,
          children: [
            for (final type in TransactionType.values)
              FilterChip(
                label: Text(type.label),
                selected: _types.contains(type),
                onSelected: (_) =>
                    setState(() => _types = _toggle(_types, type)),
              ),
          ],
        ),
        const _Title('Status'),
        Wrap(
          spacing: 8,
          children: [
            for (final status in TransactionStatus.values)
              FilterChip(
                label: Text(status.label),
                selected: _statuses.contains(status),
                onSelected: (_) =>
                    setState(() => _statuses = _toggle(_statuses, status)),
              ),
          ],
        ),
        const _Title('Período'),
        PeriodPicker(
          selected: _period,
          periods: widget.periods,
          formatters: widget.formatters,
          allowAll: true,
          onChanged: (period) => setState(() => _period = period),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => Navigator.pop(
              context,
              StatementFilterChanged(
                types: _types,
                statuses: _statuses,
                period: _period,
              ),
            ),
            child: const Text('Aplicar filtros'),
          ),
        ),
      ],
    ),
  );
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 4),
    child: Semantics(
      header: true,
      child: Text(text, style: context.texts.titleSmall),
    ),
  );
}
