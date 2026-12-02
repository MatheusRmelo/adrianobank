import 'package:material_ui/material_ui.dart';

import '../format/formatters.dart';
import '../time/calendar_date.dart';
import '../time/period.dart';
import 'app_icons.dart';
import 'app_theme.dart';
import 'kit.dart';
import '../../l10n/l10n.dart';

import 'package:intl/intl.dart';

/// Escolha de intervalo: primeiro toque marca o início; o segundo, o fim.
class CalendarSheet extends StatefulWidget {
  const CalendarSheet({
    required this.today,
    required this.initial,
    required this.formatters,
    super.key,
  });

  final CalendarDate today;
  final DateSpan initial;
  final Formatters formatters;

  @override
  State<CalendarSheet> createState() => _CalendarSheetState();
}

class _CalendarSheetState extends State<CalendarSheet> {
  late CalendarDate _month = CalendarDate(
    widget.initial.last.year,
    widget.initial.last.month,
    1,
  );
  late CalendarDate _first = widget.initial.first;
  late CalendarDate? _last = widget.initial.last;

  CalendarDate _shift(int months) {
    final date = DateTime.utc(_month.year, _month.month + months);
    return CalendarDate(date.year, date.month, 1);
  }

  void _pick(CalendarDate day) => setState(() {
    if (_last != null) {
      _first = day;
      _last = null;
    } else if (day.isBefore(_first)) {
      _last = _first;
      _first = day;
    } else {
      _last = day;
    }
  });

  void _confirm() {
    final span = CustomPeriod(_first, _last ?? _first).resolve(widget.today);
    Navigator.pop(context, CustomPeriod(span.first, span.last));
  }

  @override
  Widget build(BuildContext context) {
    final last = _last;
    final nextMonth = _shift(1);
    final canGoForward = !nextMonth.isAfter(widget.today);
    // Coluna do dia 1, com a semana começando no domingo.
    final offset = DateTime.utc(_month.year, _month.month).weekday % 7;
    final count = nextMonth.differenceInDays(_month);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        children: [
          Row(
            children: [
              RoundButton(
                icon: AppIcons.previous,
                label: context.l10n.previousMonth,
                onTap: () => setState(() => _month = _shift(-1)),
              ),
              Expanded(
                child: Text(
                  widget.formatters.monthYear(_month),
                  textAlign: TextAlign.center,
                  style: context.texts.titleMedium,
                ),
              ),
              RoundButton(
                icon: AppIcons.next,
                label: context.l10n.nextMonth,
                foreground: canGoForward ? null : context.colors.border,
                onTap: canGoForward
                    ? () => setState(() => _month = nextMonth)
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ExcludeSemantics(
            child: Row(
              children: [
                // Iniciais dos dias, de domingo a sábado, no idioma do app.
                for (final day in DateFormat(
                  null,
                  Localizations.localeOf(context).toLanguageTag(),
                ).dateSymbols.NARROWWEEKDAYS)
                  Expanded(
                    child: Text(
                      day,
                      textAlign: TextAlign.center,
                      style: context.texts.labelSmall?.copyWith(
                        color: context.colors.muted,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          for (var week = 0; week * 7 < offset + count; week++)
            Row(
              children: [
                for (var column = 0; column < 7; column++)
                  Expanded(child: _cell(week * 7 + column - offset, count)),
              ],
            ),
          const SizedBox(height: 16),
          Text(
            last == null
                ? context.l10n.rangeFrom(widget.formatters.date(_first))
                : context.l10n.dateRange(
                    widget.formatters.date(_first),
                    widget.formatters.date(last),
                  ),
            textAlign: TextAlign.center,
            style: context.texts.bodySmall?.copyWith(
              color: context.colors.muted,
            ),
          ),
          const SizedBox(height: 16),
          AppButton(label: context.l10n.usePeriod, onTap: _confirm),
        ],
      ),
    );
  }

  Widget _cell(int index, int count) {
    if (index < 0 || index >= count) return const SizedBox(height: 48);
    final day = _month.addDays(index);
    final end = _last ?? _first;
    final isEdge = day == _first || day == end;
    final inside = !day.isBefore(_first) && !day.isAfter(end);
    final enabled = !day.isAfter(widget.today);
    final colors = context.colors;
    return Pressable(
      key: ValueKey('day-${day.year}-${day.month}-${day.day}'),
      onTap: enabled ? () => _pick(day) : null,
      radius: 24,
      selected: inside,
      label: widget.formatters.date(day),
      child: ExcludeSemantics(
        child: Container(
          height: 48,
          alignment: Alignment.center,
          margin: const EdgeInsets.symmetric(vertical: 1),
          decoration: BoxDecoration(
            color: isEdge
                ? colors.brand
                : inside
                ? colors.surface
                : null,
            borderRadius: BorderRadius.circular(isEdge ? 16 : 0),
          ),
          child: Text(
            '${day.day}',
            textScaler: MediaQuery.textScalerOf(context)
                .clamp(maxScaleFactor: 1.4),
            style: context.texts.bodyLarge?.copyWith(
              color: isEdge
                  ? colors.onBrand
                  : enabled
                  ? colors.text
                  : colors.border,
            ),
          ),
        ),
      ),
    );
  }
}
