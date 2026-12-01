import 'package:material_ui/material_ui.dart';

import '../../../../core/format/formatters.dart';
import '../../../../core/time/period.dart';
import '../../../../core/widgets/app_theme.dart';
import '../../../../core/widgets/kit.dart';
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
  late Set<TransactionCategory> _categories = widget.filter.categories;
  late Period _period = widget.filter.period;

  Set<T> _toggle<T>(Set<T> current, T value) => current.contains(value)
      ? current.difference({value})
      : current.union({value});

  void _reset() => setState(() {
    _types = const {};
    _statuses = const {};
    _categories = const {};
    _period = const AllTime();
  });

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 12, 0),
        child: Row(
          children: [
            Expanded(
              child: Text('Filtrar extrato', style: context.texts.titleLarge),
            ),
            LinkButton(label: 'Redefinir', onTap: _reset),
          ],
        ),
      ),
      Flexible(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _group('Período', [
                PeriodPicker(
                  selected: _period,
                  periods: widget.periods,
                  formatters: widget.formatters,
                  allowAll: true,
                  wrap: true,
                  onChanged: (period) => setState(() => _period = period),
                ),
              ]),
              _group('Tipo', [
                for (final type in TransactionType.values)
                  AppChip(
                    label: type.label,
                    icon: type.icon,
                    selected: _types.contains(type),
                    onTap: () => setState(() => _types = _toggle(_types, type)),
                  ),
              ]),
              _group('Status', [
                for (final status in TransactionStatus.values)
                  AppChip(
                    label: status.label,
                    icon: status.icon,
                    selected: _statuses.contains(status),
                    onTap: () =>
                        setState(() => _statuses = _toggle(_statuses, status)),
                  ),
              ]),
              _group('Categoria', [
                for (final category in TransactionCategory.values)
                  AppChip(
                    label: category.label,
                    icon: category.icon,
                    selected: _categories.contains(category),
                    onTap: () => setState(
                      () => _categories = _toggle(_categories, category),
                    ),
                  ),
              ]),
            ],
          ),
        ),
      ),
      SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: AppButton(
            label: 'Aplicar filtros',
            onTap: () => Navigator.pop(
              context,
              StatementFilterChanged(
                types: _types,
                statuses: _statuses,
                categories: _categories,
                period: _period,
              ),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _group(String title, List<Widget> children) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: context.texts.labelMedium?.copyWith(
              color: context.colors.muted,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Wrap(spacing: 8, children: children),
      ],
    ),
  );
}
