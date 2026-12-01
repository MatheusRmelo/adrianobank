import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/format/formatters.dart';
import '../../../core/widgets/app_theme.dart';
import '../../transactions/domain/period_summary.dart';

/// Barras de entradas e saídas. Toque seleciona o intervalo e mostra valores.
class EvolutionChart extends StatefulWidget {
  const EvolutionChart({
    required this.summary,
    required this.formatters,
    required this.hidden,
    super.key,
  });

  final PeriodSummary summary;
  final Formatters formatters;
  final bool hidden;

  @override
  State<EvolutionChart> createState() => _EvolutionChartState();
}

class _EvolutionChartState extends State<EvolutionChart> {
  int? _selected;

  @override
  void didUpdateWidget(EvolutionChart old) {
    super.didUpdateWidget(old);
    if (old.summary != widget.summary) _selected = null;
  }

  String _dates(PeriodBucket bucket) {
    final first = widget.formatters.shortDate(bucket.first);
    return bucket.first == bucket.last
        ? first
        : '$first a ${widget.formatters.shortDate(bucket.last)}';
  }

  @override
  Widget build(BuildContext context) {
    final buckets = widget.summary.buckets;
    final colors = context.colors;
    final selected = _selected;
    final bucket = selected == null ? null : buckets[selected];
    final caption = context.texts.bodySmall?.copyWith(color: colors.muted);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 4,
          children: [
            _Legend(color: colors.chartIncome, label: 'Entradas'),
            _Legend(color: colors.chartExpense, label: 'Saídas'),
          ],
        ),
        const SizedBox(height: 8),
        // Espaço reservado: selecionar não desloca a tela.
        Text(
          bucket == null
              ? 'Toque em uma barra para ver os valores'
              : widget.hidden
              ? '${_dates(bucket)} · valores ocultos'
              : '${_dates(bucket)} · '
                    'entradas ${widget.formatters.money(bucket.income)} · '
                    'saídas ${widget.formatters.money(bucket.expense)}',
          style: caption,
        ),
        const SizedBox(height: 8),
        Semantics(
          label: widget.hidden
              ? 'Gráfico de evolução, valores ocultos'
              : 'Gráfico de evolução. '
                    'Entradas ${widget.formatters.money(widget.summary.income)}, '
                    'saídas ${widget.formatters.money(widget.summary.expense)}',
          child: LayoutBuilder(
            builder: (context, constraints) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) => setState(() {
                final slot = constraints.maxWidth / buckets.length;
                _selected = (details.localPosition.dx ~/ slot).clamp(
                  0,
                  buckets.length - 1,
                );
              }),
              child: RepaintBoundary(
                child: CustomPaint(
                  size: Size(constraints.maxWidth, 120),
                  painter: _BarsPainter(
                    buckets: buckets,
                    selected: selected,
                    income: colors.chartIncome,
                    expense: colors.chartExpense,
                    baseline: colors.muted,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.formatters.shortDate(buckets.first.first),
                style: caption,
              ),
              if (buckets.length > 1)
                Text(
                  widget.formatters.shortDate(buckets.last.last),
                  style: caption,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      const SizedBox(width: 6),
      Text(label, style: context.texts.bodySmall),
    ],
  );
}

class _BarsPainter extends CustomPainter {
  _BarsPainter({
    required this.buckets,
    required this.selected,
    required this.income,
    required this.expense,
    required this.baseline,
  });

  final List<PeriodBucket> buckets;
  final int? selected;
  final Color income;
  final Color expense;
  final Color baseline;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      Paint()..color = baseline.withValues(alpha: 0.4),
    );
    final top = buckets.fold(
      0,
      (value, b) => max(value, max(b.income.cents, b.expense.cents)),
    );
    if (top == 0) return;

    final slot = size.width / buckets.length;
    final gap = min(2.0, slot * 0.1);
    final width = min(12.0, (slot * 0.8 - gap) / 2);

    void bar(double left, int cents, Color color, bool dimmed) {
      if (cents == 0) return;
      // double só para a geometria; valores continuam inteiros.
      final height = max(2.0, size.height * (cents / top));
      final radius = Radius.circular(min(4, width / 2));
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(left, size.height - height, width, height),
          topLeft: radius,
          topRight: radius,
        ),
        Paint()..color = dimmed ? color.withValues(alpha: 0.35) : color,
      );
    }

    for (final (index, bucket) in buckets.indexed) {
      final center = slot * (index + 0.5);
      final dimmed = selected != null && selected != index;
      bar(center - gap / 2 - width, bucket.income.cents, income, dimmed);
      bar(center + gap / 2, bucket.expense.cents, expense, dimmed);
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.buckets != buckets ||
      old.selected != selected ||
      old.income != income;
}
