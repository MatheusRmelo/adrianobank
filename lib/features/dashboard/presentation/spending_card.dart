import 'package:material_ui/material_ui.dart';

import '../../../core/format/formatters.dart';
import '../../../core/money/money.dart';
import '../../../core/time/period.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_theme.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/state_views.dart';
import '../../transactions/domain/period_summary.dart';
import '../../transactions/domain/spending_comparison.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/presentation/transaction_labels.dart';
import 'evolution_chart.dart';
import '../../../l10n/l10n.dart';

/// Totais do período e evolução. Os totais são a legenda do gráfico.
class FlowCard extends StatelessWidget {
  const FlowCard({
    required this.summary,
    required this.formatters,
    required this.hidden,
    required this.period,
    this.comparison,
    super.key,
  });

  final Period period;
  final SpendingComparison? comparison;
  final PeriodSummary summary;
  final Formatters formatters;
  final bool hidden;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _total(
              context,
              context.l10n.income,
              context.colors.chartIncome,
              summary.income,
            ),
            const SizedBox(width: 16),
            _total(
              context,
              context.l10n.expenses,
              context.colors.chartExpense,
              summary.expense,
            ),
          ],
        ),
        if (comparison?.percent case final percent? when !hidden)
          _Comparison(percent: percent, period: period),
        const SizedBox(height: 16),
        EvolutionChart(
          summary: summary,
          formatters: formatters,
          hidden: hidden,
        ),
      ],
    ),
  );

  Widget _total(BuildContext context, String label, Color color, Money value) =>
      Expanded(
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      style: context.texts.bodySmall?.copyWith(
                        color: context.colors.muted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: PrivateText(
                  formatters.money(value),
                  hidden: hidden,
                  style: context.texts.titleLarge,
                ),
              ),
            ],
          ),
        ),
      );
}

class _Comparison extends StatelessWidget {
  const _Comparison({required this.percent, required this.period});

  final int percent;
  final Period period;

  String _base(L10n l10n) => switch (period) {
    LastDays(:final days) => l10n.compareDays(days),
    CurrentMonth() => l10n.compareMonth,
    _ => l10n.comparePrevious,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final size = percent.abs() > 999 ? l10n.over999 : '${percent.abs()}';
    final base = _base(l10n);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        children: [
          Icon(
            percent > 0 ? AppIcons.trendUp : AppIcons.trendDown,
            size: 18,
            color: context.colors.text,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              percent == 0
                  ? l10n.spentSame(base)
                  : percent > 0
                  ? l10n.spentMore(size, base)
                  : l10n.spentLess(size, base),
              style: context.texts.labelMedium,
            ),
          ),
        ],
      ),
    );
  }
}

/// Para onde foi o dinheiro. Tocar abre o extrato da categoria.
class CategoryCard extends StatelessWidget {
  const CategoryCard({
    required this.summary,
    required this.formatters,
    required this.hidden,
    required this.onOpen,
    super.key,
  });

  static const _visible = 4;

  final PeriodSummary summary;
  final Formatters formatters;
  final bool hidden;
  final ValueChanged<TransactionCategory> onOpen;

  @override
  Widget build(BuildContext context) {
    final top = summary.byCategory.first.total.cents;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(8, 20, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SectionTitle(context.l10n.whereMoneyWent),
          ),
          const SizedBox(height: 8),
          for (final item in summary.byCategory.take(_visible))
            Pressable(
              onTap: () => onOpen(item.category),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    IconTile(icon: item.category.icon, size: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              spacing: 8,
                              children: [
                                Text(
                                  item.category.labelIn(context.l10n),
                                  style: context.texts.bodyLarge,
                                ),
                                PrivateText(
                                  formatters.money(item.total),
                                  hidden: hidden,
                                  style: context.texts.bodyLarge,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          // double só para a largura da barra.
                          ExcludeSemantics(
                            child: _Bar(
                              fraction: hidden ? 0 : item.total.cents / top,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(4),
    child: Container(
      height: 6,
      width: double.infinity,
      color: context.colors.surface,
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: fraction,
        child: Container(
          decoration: BoxDecoration(
            color: context.colors.chartExpense,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    ),
  );
}
