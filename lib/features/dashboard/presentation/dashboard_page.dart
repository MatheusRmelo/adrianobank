import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/formatters.dart';
import '../../../core/time/period.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_theme.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/period_picker.dart';
import '../../../core/widgets/state_views.dart';
import '../../budgets/presentation/budget_card.dart';
import '../../preferences/domain/preferences.dart';
import '../../preferences/presentation/preferences_cubit.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/domain/transaction_filter.dart';
import '../../transactions/presentation/sync/sync_banner.dart';
import '../../transactions/presentation/sync/sync_cubit.dart';
import '../../transactions/presentation/transaction_tile.dart';
import '../domain/get_dashboard.dart';
import 'dashboard_bloc.dart';
import 'dashboard_hero.dart';
import 'spending_card.dart';
import '../../../l10n/l10n.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    required this.formatters,
    required this.periods,
    required this.onOpenTransaction,
    required this.onOpenStatement,
    required this.onOpenCrypto,
    required this.onOpenProfile,
    required this.onOpenBudgets,
    super.key,
  });

  final Formatters formatters;
  final PeriodResolver periods;
  final ValueChanged<Transaction> onOpenTransaction;

  /// Abre o extrato já filtrado.
  final ValueChanged<TransactionFilter> onOpenStatement;
  final VoidCallback onOpenCrypto;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenBudgets;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: AppTheme.onHeroOverlay,
    child: Scaffold(
      body: RefreshIndicator(
        color: context.colors.onAccent,
        backgroundColor: context.colors.accent,
        onRefresh: () => context.read<SyncCubit>().refresh(),
        child: BlocBuilder<DashboardBloc, DashboardState>(
          builder: (context, state) =>
              BlocSelector<PreferencesCubit, Preferences, bool>(
                selector: (preferences) => preferences.hideBalance,
                builder: (context, hidden) => _content(context, state, hidden),
              ),
        ),
      ),
    ),
  );

  Widget _content(BuildContext context, DashboardState state, bool hidden) {
    final data = state.data;
    return CustomScrollView(
      key: const PageStorageKey('dashboard'),
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: DashboardHero(
            balance: data?.balance,
            hidden: hidden,
            formatters: formatters,
            onOpenProfile: onOpenProfile,
            onOpenPending: () => onOpenStatement(
              const TransactionFilter(
                types: {TransactionType.debit},
                statuses: {TransactionStatus.pending},
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(child: SyncBanner(formatters: formatters)),
        if (data == null)
          SliverToBoxAdapter(child: _Unavailable(failure: state))
        else
          ..._sections(context, state, data, hidden),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }

  List<Widget> _sections(
    BuildContext context,
    DashboardState state,
    Dashboard data,
    bool hidden,
  ) {
    const gutter = EdgeInsets.symmetric(horizontal: AppTheme.gutter);
    final failure = state.failure;
    return [
      if (failure != null)
        SliverToBoxAdapter(
          child: NoticeBanner(
            icon: AppIcons.error,
            message: failureMessage(context, failure),
          ),
        ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 20, 12, 24),
          child: _Shortcuts(
            onOpenStatement: onOpenStatement,
            onOpenCrypto: onOpenCrypto,
          ),
        ),
      ),
      SliverPadding(
        padding: gutter,
        sliver: SliverToBoxAdapter(
          child: BudgetCard(
            forAlerts: true,
            formatters: formatters,
            hidden: hidden,
            onOpen: onOpenBudgets,
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: PeriodPicker(
          selected: state.period,
          periods: periods,
          formatters: formatters,
          onChanged: (period) =>
              context.read<DashboardBloc>().add(DashboardRequested(period)),
        ),
      ),
      SliverPadding(
        padding: gutter.copyWith(top: 12),
        sliver: SliverToBoxAdapter(
          child: FlowCard(
            summary: data.summary,
            comparison: data.comparison,
            period: state.period,
            formatters: formatters,
            hidden: hidden,
          ),
        ),
      ),
      if (data.summary.byCategory.isNotEmpty)
        SliverPadding(
          padding: gutter.copyWith(top: 12),
          sliver: SliverToBoxAdapter(
            child: CategoryCard(
              summary: data.summary,
              formatters: formatters,
              hidden: hidden,
              onOpen: (category) => onOpenStatement(
                TransactionFilter(
                  types: const {TransactionType.debit},
                  statuses: const {TransactionStatus.completed},
                  categories: {category},
                  period: state.period,
                ),
              ),
            ),
          ),
        ),
      SliverPadding(
        padding: gutter,
        sliver: SliverToBoxAdapter(
          child: BudgetCard(
            forAlerts: false,
            formatters: formatters,
            hidden: hidden,
            onOpen: onOpenBudgets,
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 24, 12, 4),
        sliver: SliverToBoxAdapter(
          child: Row(
            children: [
              Expanded(child: SectionTitle(context.l10n.recentTransactions)),
              LinkButton(
                label: context.l10n.seeAll,
                onTap: () => onOpenStatement(const TransactionFilter()),
              ),
            ],
          ),
        ),
      ),
      if (data.recent.isEmpty)
        SliverToBoxAdapter(
          child: MessageView(
            icon: AppIcons.statement,
            title: context.l10n.noTransactionsTitle,
            message: context.l10n.noTransactionsMessage,
          ),
        )
      else
        SliverList.builder(
          itemCount: data.recent.length,
          itemBuilder: (context, index) {
            final item = data.recent[index];
            return TransactionTile(
              key: ValueKey(item.id),
              transaction: item,
              formatters: formatters,
              hidden: hidden,
              dateLabel: formatters.shortDay(
                periods.zone.dateOf(item.occurredAt),
                periods.today,
              ),
              onTap: () => onOpenTransaction(item),
            );
          },
        ),
    ];
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.failure});

  final DashboardState failure;

  @override
  Widget build(BuildContext context) => BlocBuilder<SyncCubit, SyncState>(
    builder: (context, sync) {
      final error = failure.failure ?? sync.failure;
      return error == null || sync.isSyncing
          ? const SkeletonList()
          : MessageView.failure(
              error,
              onRetry: () {
                context.read<DashboardBloc>().add(const DashboardRequested());
                context.read<SyncCubit>().refresh();
              },
            );
    },
  );
}

/// Atalhos: cada um leva a uma lista já filtrada.
class _Shortcuts extends StatelessWidget {
  const _Shortcuts({required this.onOpenStatement, required this.onOpenCrypto});

  final ValueChanged<TransactionFilter> onOpenStatement;
  final VoidCallback onOpenCrypto;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _item(
        context,
        AppIcons.income,
        context.l10n.chipReceived,
        () => onOpenStatement(
          const TransactionFilter(types: {TransactionType.credit}),
        ),
      ),
      _item(
        context,
        AppIcons.expense,
        context.l10n.chipSent,
        () => onOpenStatement(
          const TransactionFilter(types: {TransactionType.debit}),
        ),
      ),
      _item(
        context,
        AppIcons.pending,
        context.l10n.chipPending,
        () => onOpenStatement(
          const TransactionFilter(statuses: {TransactionStatus.pending}),
        ),
      ),
      _item(context, AppIcons.crypto, context.l10n.myCrypto, onOpenCrypto),
    ],
  );

  Widget _item(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) => Expanded(
    child: Pressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: Column(
          children: [
            IconTile(icon: icon, size: 58),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, style: context.texts.labelSmall),
            ),
          ],
        ),
      ),
    ),
  );
}
