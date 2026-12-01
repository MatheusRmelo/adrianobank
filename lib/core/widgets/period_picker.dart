import 'package:material_ui/material_ui.dart';

import '../format/formatters.dart';
import '../time/period.dart';
import 'app_icons.dart';
import 'calendar_sheet.dart';
import 'kit.dart';

/// Atalhos de período, com intervalo personalizado.
class PeriodPicker extends StatelessWidget {
  const PeriodPicker({
    required this.selected,
    required this.periods,
    required this.formatters,
    required this.onChanged,
    this.allowAll = false,
    this.wrap = false,
    super.key,
  });

  final Period selected;
  final PeriodResolver periods;
  final Formatters formatters;
  final ValueChanged<Period> onChanged;
  final bool allowAll;

  /// Quebra linhas em vez de rolar na horizontal.
  final bool wrap;

  static const _presets = <(String, Period)>[
    ('7 dias', LastDays(7)),
    ('30 dias', LastDays(30)),
    ('Este mês', CurrentMonth()),
    ('90 dias', LastDays(90)),
  ];

  @override
  Widget build(BuildContext context) {
    final custom = selected;
    final chips = [
      for (final (label, period) in [
        if (allowAll) ('Tudo', const AllTime() as Period),
        ..._presets,
      ])
        AppChip(
          label: label,
          selected: selected == period,
          onTap: () => onChanged(period),
        ),
      AppChip(
        icon: AppIcons.calendar,
        label: custom is CustomPeriod
            ? '${formatters.shortDate(custom.first)} a '
                  '${formatters.shortDate(custom.last)}'
            : 'Escolher datas',
        selected: custom is CustomPeriod,
        onTap: () => _pickCustom(context),
      ),
    ];
    return wrap ? Wrap(spacing: 8, children: chips) : ChipRow(children: chips);
  }

  Future<void> _pickCustom(BuildContext context) async {
    final today = periods.today;
    final picked = await showAppSheet<Period>(
      context,
      (_) => CalendarSheet(
        today: today,
        initial: periods.span(selected) ?? DateSpan(today.addDays(-6), today),
        formatters: formatters,
      ),
    );
    if (picked != null) onChanged(picked);
  }
}
