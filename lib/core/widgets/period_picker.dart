import 'package:material_ui/material_ui.dart';

import '../format/formatters.dart';
import '../time/period.dart';
import 'app_icons.dart';
import 'calendar_sheet.dart';
import 'kit.dart';
import '../../l10n/l10n.dart';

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

  @override
  Widget build(BuildContext context) {
    final custom = selected;
    final l10n = context.l10n;
    final chips = [
      for (final (label, period) in <(String, Period)>[
        if (allowAll) (l10n.periodAll, const AllTime()),
        (l10n.period7Days, const LastDays(7)),
        (l10n.period30Days, const LastDays(30)),
        (l10n.periodThisMonth, const CurrentMonth()),
        (l10n.period90Days, const LastDays(90)),
      ])
        AppChip(
          label: label,
          selected: selected == period,
          onTap: () => onChanged(period),
        ),
      AppChip(
        icon: AppIcons.calendar,
        label: custom is CustomPeriod
            ? l10n.dateRange(
                formatters.shortDate(custom.first),
                formatters.shortDate(custom.last),
              )
            : l10n.pickDates,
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
