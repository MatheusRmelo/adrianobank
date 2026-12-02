import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/format/formatters.dart';
import '../../../../core/time/calendar_date.dart';
import '../../../../core/time/period.dart';
import '../../../../core/widgets/app_icons.dart';
import '../../../../core/widgets/app_theme.dart';
import '../../../../core/widgets/kit.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../preferences/presentation/preferences_cubit.dart';
import '../../../preferences/presentation/privacy.dart';
import '../../domain/transaction.dart';
import '../../domain/transaction_filter.dart';
import '../sync/sync_banner.dart';
import '../sync/sync_cubit.dart';
import '../transaction_labels.dart';
import '../transaction_tile.dart';
import 'statement_bloc.dart';
import 'statement_filters.dart';
import '../../../../l10n/l10n.dart';

class StatementPage extends StatefulWidget {
  const StatementPage({
    required this.formatters,
    required this.periods,
    required this.onOpenTransaction,
    super.key,
  });

  final Formatters formatters;
  final PeriodResolver periods;
  final ValueChanged<Transaction> onOpenTransaction;

  @override
  State<StatementPage> createState() => _StatementPageState();
}

class _StatementPageState extends State<StatementPage> {
  late final TextEditingController _search = TextEditingController(
    text: _bloc.state.filter.query,
  );

  StatementBloc get _bloc => context.read<StatementBloc>();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    _bloc.add(const StatementFilterReplaced(TransactionFilter()));
  }

  void _onFilterChanged(BuildContext context, StatementState state) {
    // A busca também muda por atalhos vindos de outras telas.
    final query = state.filter.query;
    if (TransactionFilter.sanitizeQuery(_search.text) != query) {
      _search.text = query;
    }
    final scroll = PrimaryScrollController.maybeOf(context);
    if (scroll != null && scroll.hasClients) scroll.jumpTo(0);
  }

  Future<void> _openFilters() async {
    final bloc = _bloc;
    final change = await showAppSheet<StatementFilterChanged>(
      context,
      (_) => StatementFilters(
        filter: bloc.state.filter,
        periods: widget.periods,
        formatters: widget.formatters,
      ),
    );
    if (change != null && !bloc.isClosed) bloc.add(change);
  }

  /// Pede a próxima página perto do fim; o Bloc ignora pedidos repetidos.
  bool _onScroll(ScrollNotification notification) {
    final state = _bloc.state;
    if (notification.metrics.axis == Axis.vertical &&
        notification.metrics.extentAfter < 400 &&
        state.hasMore &&
        state.pageFailure == null) {
      _bloc.add(const StatementNextPageRequested());
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        PageHeader(
          title: context.l10n.tabStatement,
          large: true,
          trailing: const PrivacyButton(),
        ),
        _SearchBar(
          controller: _search,
          onChanged: (text) => _bloc.add(StatementQueryChanged(text)),
          onOpenFilters: _openFilters,
        ),
        BlocSelector<StatementBloc, StatementState, TransactionFilter>(
          selector: (state) => state.filter,
          builder: (context, filter) => _FilterBar(
            filter: filter,
            periods: widget.periods,
            formatters: widget.formatters,
            onChanged: _bloc.add,
            onClear: _clear,
          ),
        ),
        SyncBanner(formatters: widget.formatters),
        Expanded(
          child: RefreshIndicator(
            color: context.colors.onAccent,
            backgroundColor: context.colors.accent,
            onRefresh: () => context.read<SyncCubit>().refresh(),
            child: NotificationListener<ScrollNotification>(
              onNotification: _onScroll,
              child: BlocConsumer<StatementBloc, StatementState>(
                // Filtro novo começa do topo; os demais mantêm a posição.
                listenWhen: (before, after) => before.filter != after.filter,
                listener: _onFilterChanged,
                builder: (context, state) => CustomScrollView(
                  key: const PageStorageKey('statement'),
                  primary: true,
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: _slivers(
                    context,
                    state,
                    context.select<PreferencesCubit, bool>(
                      (cubit) => cubit.state.hideBalance,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  List<Widget> _slivers(
    BuildContext context,
    StatementState state,
    bool hidden,
  ) {
    Widget box(Widget child) => SliverToBoxAdapter(child: child);
    final failure = state.failure;

    if (state.status == StatementStatus.failure && failure != null) {
      return [
        box(
          MessageView.failure(
            failure,
            onRetry: () => _bloc.add(const StatementRefreshed()),
          ),
        ),
      ];
    }
    if (state.items.isEmpty && !state.hasLedger) {
      return [
        box(
          BlocBuilder<SyncCubit, SyncState>(
            builder: (context, sync) {
              final failure = sync.failure;
              return failure == null || sync.isSyncing
                  ? const SkeletonList(count: 8)
                  : MessageView.failure(
                      failure,
                      onRetry: () => context.read<SyncCubit>().refresh(),
                    );
            },
          ),
        ),
      ];
    }
    if (state.status == StatementStatus.loading) {
      return [box(const SkeletonList(count: 8))];
    }
    if (state.items.isEmpty) {
      return [
        box(
          state.filter.isActive
              ? MessageView(
                  icon: AppIcons.searchEmpty,
                  title: context.l10n.noResultsTitle,
                  message: context.l10n.noResultsMessage,
                  actionLabel: context.l10n.clearFilters,
                  onAction: _clear,
                )
              : MessageView(
                  icon: AppIcons.statement,
                  title: context.l10n.noTransactionsTitle,
                  message: context.l10n.noTransactionsMessage,
                ),
        ),
      ];
    }

    return [
      if (failure != null)
        box(
          NoticeBanner(
            icon: AppIcons.error,
            message: failureMessage(context, failure),
          ),
        ),
      for (final (day, items) in _groups(state.items))
        SliverMainAxisGroup(
          slivers: [
            PinnedHeaderSliver(
              child: _DayHeader(
                widget.formatters.dayHeader(day, widget.periods.today),
              ),
            ),
            SliverList.builder(
              itemCount: items.length,
              itemBuilder: (context, index) => TransactionTile(
                key: ValueKey(items[index].id),
                transaction: items[index],
                formatters: widget.formatters,
                hidden: hidden,
                onTap: () => widget.onOpenTransaction(items[index]),
              ),
            ),
          ],
        ),
      box(
        _ListEnd(
          state: state,
          onRetry: () => _bloc.add(const StatementNextPageRequested()),
        ),
      ),
    ];
  }

  /// Agrupa pelo dia no fuso local. A lista já chega ordenada.
  List<(CalendarDate, List<Transaction>)> _groups(List<Transaction> items) {
    final groups = <(CalendarDate, List<Transaction>)>[];
    for (final item in items) {
      final day = widget.periods.zone.dateOf(item.occurredAt);
      if (groups.isEmpty || groups.last.$1 != day) groups.add((day, []));
      groups.last.$2.add(item);
    }
    return groups;
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.onChanged,
    required this.onOpenFilters,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onOpenFilters;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: const Key('search'),
              controller: controller,
              maxLength: TransactionFilter.maxQueryLength,
              textInputAction: TextInputAction.search,
              cursorColor: colors.brand,
              style: context.texts.bodyMedium,
              decoration: InputDecoration(
                hintText: context.l10n.searchHint,
                hintStyle: context.texts.bodyMedium?.copyWith(
                  color: colors.muted,
                ),
                prefixIcon: Icon(
                  AppIcons.search,
                  size: 20,
                  color: colors.muted,
                ),
                counterText: '',
                filled: true,
                fillColor: colors.surface,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(26),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(26),
                  borderSide: BorderSide(color: colors.brand, width: 1.5),
                ),
              ),
              onChanged: onChanged,
            ),
          ),
          const SizedBox(width: 4),
          BlocSelector<StatementBloc, StatementState, bool>(
            selector: (state) => state.filter.copyWith(query: '').isActive,
            builder: (context, active) => RoundButton(
              key: const Key('filters'),
              icon: AppIcons.filters,
              label: active ? context.l10n.filtersActive : context.l10n.filters,
              badge: active,
              onTap: onOpenFilters,
            ),
          ),
        ],
      ),
    );
  }
}

/// Filtros de um toque e, se houver outros ativos, o resumo deles.
class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.filter,
    required this.periods,
    required this.formatters,
    required this.onChanged,
    required this.onClear,
  });

  final TransactionFilter filter;
  final PeriodResolver periods;
  final Formatters formatters;
  final ValueChanged<StatementEvent> onChanged;
  final VoidCallback onClear;

  void _set({Set<TransactionType>? types, Set<TransactionStatus>? statuses}) =>
      onChanged(
        StatementFilterChanged(
          types: types ?? filter.types,
          statuses: statuses ?? filter.statuses,
          categories: filter.categories,
          period: filter.period,
        ),
      );

  bool _only(TransactionType type) =>
      filter.types.length == 1 && filter.types.contains(type);

  @override
  Widget build(BuildContext context) {
    const pending = {TransactionStatus.pending};
    final isPending =
        filter.statuses.length == 1 &&
        filter.statuses.contains(TransactionStatus.pending);
    final span = periods.span(filter.period);
    final l10n = context.l10n;
    final details = [
      if (filter.types.length > 1) ...filter.types.map((e) => e.labelIn(l10n)),
      if (!isPending) ...filter.statuses.map((e) => e.labelIn(l10n)),
      ...filter.categories.map((e) => e.labelIn(l10n)),
      if (span != null)
        l10n.dateRange(formatters.date(span.first), formatters.date(span.last)),
      if (filter.query.isNotEmpty) l10n.quoted(filter.query),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChipRow(
          children: [
            AppChip(
              label: l10n.chipAll,
              selected: !filter.isActive,
              onTap: onClear,
            ),
            for (final type in TransactionType.values)
              AppChip(
                label: type == TransactionType.credit
                    ? l10n.chipReceived
                    : l10n.chipSent,
                icon: type.icon,
                selected: _only(type),
                onTap: () => _set(types: _only(type) ? const {} : {type}),
              ),
            AppChip(
              label: l10n.chipPending,
              icon: AppIcons.pending,
              selected: isPending,
              onTap: () => _set(statuses: isPending ? const {} : pending),
            ),
          ],
        ),
        if (details.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 12, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    details.join(' · '),
                    style: context.texts.bodySmall?.copyWith(
                      color: context.colors.muted,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                LinkButton(label: l10n.clear, onTap: onClear),
              ],
            ),
          ),
      ],
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Container(
      width: double.infinity,
      color: context.colors.background,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
      child: Text(
        label,
        style: context.texts.labelMedium?.copyWith(color: context.colors.muted),
      ),
    ),
  );
}

class _ListEnd extends StatelessWidget {
  const _ListEnd({required this.state, required this.onRetry});

  final StatementState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Center(
      child: state.pageFailure != null
          ? LinkButton(label: context.l10n.loadMoreFailed, onTap: onRetry)
          : Text(
              state.hasMore ? context.l10n.loadingMore : context.l10n.listEnd,
              style: context.texts.bodySmall?.copyWith(
                color: context.colors.muted,
              ),
            ),
    ),
  );
}
