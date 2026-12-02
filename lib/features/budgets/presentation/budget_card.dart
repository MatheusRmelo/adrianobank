import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/formatters.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_theme.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/state_views.dart';
import '../../transactions/presentation/transaction_labels.dart';
import '../domain/budget.dart';
import 'budget_cubit.dart';
import '../../../l10n/l10n.dart';

extension BudgetLabels on BudgetStatus {
  String describe(L10n l10n, Formatters formatters, {required bool hidden}) =>
      switch (level) {
        BudgetLevel.exceeded =>
          hidden
              ? l10n.budgetExceededHidden
              : l10n.budgetExceeded(formatters.money(-remaining)),
        BudgetLevel.reached => l10n.budgetReached,
        BudgetLevel.near || BudgetLevel.ok =>
          hidden
              ? l10n.budgetUsedHidden(percent)
              : l10n.budgetUsed(percent, formatters.money(remaining)),
      };
}

/// Resumo no início. Avisos ficam no topo da tela; sem avisos, o resumo (ou o
/// convite para criar limites) fica mais abaixo.
class BudgetCard extends StatelessWidget {
  const BudgetCard({
    required this.formatters,
    required this.hidden,
    required this.onOpen,
    required this.forAlerts,
    super.key,
  });

  final Formatters formatters;
  final bool hidden;
  final VoidCallback onOpen;

  /// Posição de avisos: some se não houver nenhum, e vice-versa.
  final bool forAlerts;

  @override
  Widget build(BuildContext context) => BlocBuilder<BudgetCubit, BudgetState>(
    builder: (context, state) {
      final items = state.items;
      if (items == null) return const SizedBox.shrink();
      final alerts = state.alerts;
      if (forAlerts == alerts.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: EdgeInsets.only(
          top: forAlerts ? 0 : 12,
          bottom: forAlerts ? 20 : 0,
        ),
        child: Pressable(
          onTap: onOpen,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: alerts.isEmpty
                  ? context.colors.background
                  : context.colors.warning,
              borderRadius: BorderRadius.circular(AppTheme.radius),
              border: alerts.isEmpty
                  ? Border.all(color: context.colors.border)
                  : null,
            ),
            child: alerts.isEmpty
                ? _line(
                    context,
                    AppIcons.budget,
                    items.isEmpty
                        ? context.l10n.createBudgets
                        : context.l10n.monthBudgets,
                    items.isEmpty
                        ? context.l10n.chooseBudgets
                        : context.l10n.budgetsOnTrack,
                  )
                : Column(
                    spacing: 14,
                    children: [
                      for (final item in alerts)
                        _line(
                          context,
                          item.category.icon,
                          item.category.labelIn(context.l10n),
                          item.describe(
                            context.l10n,
                            formatters,
                            hidden: hidden,
                          ),
                          last: item == alerts.first,
                        ),
                    ],
                  ),
          ),
        ),
      );
    },
  );

  Widget _line(
    BuildContext context,
    IconData icon,
    String title,
    String text, {
    bool last = true,
  }) => Row(
    children: [
      Icon(icon, size: 22, color: context.colors.text),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: context.texts.bodyLarge),
            Text(text, style: context.texts.bodySmall),
          ],
        ),
      ),
      if (last) Icon(AppIcons.next, size: 18, color: context.colors.text),
    ],
  );
}

/// Barra de uso, cheia quando o limite é atingido.
class BudgetBar extends StatelessWidget {
  const BudgetBar(this.status, {super.key});

  final BudgetStatus status;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Container(
        height: 8,
        width: double.infinity,
        color: context.colors.surface,
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          // double só para a largura.
          widthFactor: (status.percent / 100).clamp(0, 1),
          child: ColoredBox(
            color: switch (status.level) {
              BudgetLevel.ok => context.colors.chartIncome,
              BudgetLevel.near => context.colors.accent,
              BudgetLevel.reached ||
              BudgetLevel.exceeded => context.colors.danger,
            },
            child: const SizedBox.expand(),
          ),
        ),
      ),
    ),
  );
}

/// Valor de um limite, com privacidade.
class BudgetAmount extends StatelessWidget {
  const BudgetAmount(
    this.status,
    this.formatters, {
    required this.hidden,
    super.key,
  });

  final BudgetStatus status;
  final Formatters formatters;
  final bool hidden;

  @override
  Widget build(BuildContext context) => PrivateText(
    context.l10n.spentOfLimit(
      formatters.money(status.spent),
      formatters.money(status.limit),
    ),
    hidden: hidden,
    style: context.texts.bodySmall?.copyWith(color: context.colors.muted),
  );
}
