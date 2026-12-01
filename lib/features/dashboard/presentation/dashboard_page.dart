import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/formatters.dart';
import '../../../core/money/money.dart';
import '../../../core/time/period.dart';
import '../../../core/widgets/app_theme.dart';
import '../../../core/widgets/period_picker.dart';
import '../../../core/widgets/state_views.dart';
import '../../preferences/domain/preferences.dart';
import '../../preferences/presentation/preferences_cubit.dart';
import '../../transactions/domain/ledger.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/presentation/sync/sync_banner.dart';
import '../../transactions/presentation/sync/sync_cubit.dart';
import '../../transactions/presentation/transaction_tile.dart';
import '../domain/get_dashboard.dart';
import 'dashboard_bloc.dart';
import 'evolution_chart.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    required this.formatters,
    required this.periods,
    required this.onOpenTransaction,
    required this.onOpenStatement,
    required this.onOpenSettings,
    super.key,
  });

  final Formatters formatters;
  final PeriodResolver periods;
  final ValueChanged<Transaction> onOpenTransaction;
  final VoidCallback onOpenStatement;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('AdrianoBank'),
      actions: [
        IconButton(
          tooltip: 'Configurações',
          icon: const Icon(Icons.settings_outlined),
          onPressed: onOpenSettings,
        ),
      ],
    ),
    body: RefreshIndicator(
      onRefresh: () => context.read<SyncCubit>().refresh(),
      child: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) => CustomScrollView(
          key: const PageStorageKey('dashboard'),
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: SyncBanner(formatters: formatters)),
            ..._content(context, state),
          ],
        ),
      ),
    ),
  );

  List<Widget> _content(BuildContext context, DashboardState state) {
    final data = state.data;
    if (data == null) {
      return [
        SliverToBoxAdapter(
          child: BlocBuilder<SyncCubit, SyncState>(
            builder: (context, sync) {
              final failure = state.failure ?? sync.failure;
              return failure == null || sync.isSyncing
                  ? const SkeletonList()
                  : MessageView.failure(
                      failure,
                      onRetry: () {
                        context.read<DashboardBloc>().add(
                          const DashboardRequested(),
                        );
                        context.read<SyncCubit>().refresh();
                      },
                    );
            },
          ),
        ),
      ];
    }
    return [
      BlocSelector<PreferencesCubit, Preferences, bool>(
        selector: (preferences) => preferences.hideBalance,
        builder: (context, hidden) => SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: _Header(
                data: data,
                state: state,
                hidden: hidden,
                formatters: formatters,
                periods: periods,
                onOpenStatement: onOpenStatement,
              ),
            ),
            if (data.recent.isEmpty)
              const SliverToBoxAdapter(
                child: MessageView(
                  icon: Icons.receipt_long_outlined,
                  title: 'Nenhuma transação ainda',
                  message: 'Suas movimentações vão aparecer aqui.',
                ),
              )
            else
              SliverList.builder(
                itemCount: data.recent.length,
                itemBuilder: (context, index) => TransactionTile(
                  key: ValueKey(data.recent[index].id),
                  transaction: data.recent[index],
                  formatters: formatters,
                  hidden: hidden,
                  showDate: true,
                  onTap: () => onOpenTransaction(data.recent[index]),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.data,
    required this.state,
    required this.hidden,
    required this.formatters,
    required this.periods,
    required this.onOpenStatement,
  });

  final Dashboard data;
  final DashboardState state;
  final bool hidden;
  final Formatters formatters;
  final PeriodResolver periods;
  final VoidCallback onOpenStatement;

  @override
  Widget build(BuildContext context) {
    final failure = state.failure;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (failure != null)
          NoticeBanner(
            icon: Icons.error_outline,
            message: failureMessage(failure),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BalanceView(
                balance: data.balance,
                hidden: hidden,
                formatters: formatters,
              ),
              const SizedBox(height: 24),
              PeriodPicker(
                selected: state.period,
                periods: periods,
                formatters: formatters,
                onChanged: (period) => context.read<DashboardBloc>().add(
                  DashboardRequested(period),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Total(
                    label: 'Entradas',
                    icon: Icons.south_west,
                    color: context.colors.income,
                    value: data.summary.income,
                    hidden: hidden,
                    formatters: formatters,
                  ),
                  const SizedBox(width: 12),
                  _Total(
                    label: 'Saídas',
                    icon: Icons.north_east,
                    color: context.colors.expense,
                    value: data.summary.expense,
                    hidden: hidden,
                    formatters: formatters,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              EvolutionChart(
                summary: data.summary,
                formatters: formatters,
                hidden: hidden,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        'Transações recentes',
                        style: context.texts.titleMedium,
                      ),
                    ),
                    TextButton(
                      onPressed: onOpenStatement,
                      child: const Text('Ver extrato'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BalanceView extends StatelessWidget {
  const _BalanceView({
    required this.balance,
    required this.hidden,
    required this.formatters,
  });

  final Balance balance;
  final bool hidden;
  final Formatters formatters;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              'Saldo disponível',
              style: context.texts.bodyMedium?.copyWith(
                color: context.colors.muted,
              ),
            ),
          ),
          IconButton(
            tooltip: hidden ? 'Exibir valores' : 'Ocultar valores',
            icon: Icon(
              hidden
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
            ),
            onPressed: context.read<PreferencesCubit>().toggleBalance,
          ),
        ],
      ),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: PrivateText(
          key: const Key('balance'),
          formatters.money(balance.available),
          hidden: hidden,
          style: context.texts.displaySmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      if (!balance.reserved.isZero)
        PrivateText(
          'Já descontados ${formatters.money(balance.reserved)} '
          'de saídas pendentes',
          hidden: hidden,
          style: context.texts.bodySmall?.copyWith(color: context.colors.muted),
        ),
    ],
  );
}

class _Total extends StatelessWidget {
  const _Total({
    required this.label,
    required this.icon,
    required this.color,
    required this.value,
    required this.hidden,
    required this.formatters,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Money value;
  final bool hidden;
  final Formatters formatters;

  @override
  Widget build(BuildContext context) => Expanded(
    child: MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppTheme.radius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 6),
                Flexible(child: Text(label, style: context.texts.bodySmall)),
              ],
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: PrivateText(
                formatters.money(value),
                hidden: hidden,
                style: context.texts.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
