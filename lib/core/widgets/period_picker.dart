import 'package:material_ui/material_ui.dart';

import '../format/formatters.dart';
import '../time/calendar_date.dart';
import '../time/period.dart';

/// Chips de período, com intervalo personalizado.
class PeriodPicker extends StatelessWidget {
  const PeriodPicker({
    required this.selected,
    required this.periods,
    required this.formatters,
    required this.onChanged,
    this.allowAll = false,
    super.key,
  });

  final Period selected;
  final PeriodResolver periods;
  final Formatters formatters;
  final ValueChanged<Period> onChanged;
  final bool allowAll;

  static const _presets = <(String, Period)>[
    ('7 dias', LastDays(7)),
    ('30 dias', LastDays(30)),
    ('Este mês', CurrentMonth()),
    ('90 dias', LastDays(90)),
  ];

  @override
  Widget build(BuildContext context) {
    final custom = selected;
    return Wrap(
      spacing: 8,
      children: [
        for (final (label, period) in [
          if (allowAll) ('Tudo', const AllTime() as Period),
          ..._presets,
        ])
          ChoiceChip(
            label: Text(label),
            showCheckmark: false,
            selected: selected == period,
            onSelected: (_) => onChanged(period),
          ),
        ChoiceChip(
          avatar: const Icon(Icons.calendar_today, size: 16),
          showCheckmark: false,
          label: Text(
            custom is CustomPeriod
                ? '${formatters.shortDate(custom.first)} a '
                      '${formatters.shortDate(custom.last)}'
                : 'Personalizado',
          ),
          selected: custom is CustomPeriod,
          onSelected: (_) => _pickCustom(context),
        ),
      ],
    );
  }

  Future<void> _pickCustom(BuildContext context) async {
    DateTime wall(CalendarDate date) =>
        DateTime(date.year, date.month, date.day);
    CalendarDate calendar(DateTime date) =>
        CalendarDate(date.year, date.month, date.day);

    final today = periods.today;
    final span = periods.span(selected) ?? DateSpan(today.addDays(-6), today);
    final range = await showDateRangePicker(
      context: context,
      firstDate: wall(today.addDays(-5 * 366)),
      lastDate: wall(today),
      initialDateRange: DateTimeRange(
        start: wall(span.first),
        end: wall(span.last),
      ),
      helpText: 'Escolha o período (até ${CustomPeriod.maxDays} dias)',
    );
    if (range == null) return;
    // Normaliza já aqui: o rótulo mostra exatamente o que será consultado.
    final picked = CustomPeriod(
      calendar(range.start),
      calendar(range.end),
    ).resolve(today);
    onChanged(CustomPeriod(picked.first, picked.last));
  }
}
