import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/format/formatters.dart';
import '../../../../core/time/calendar_date.dart';
import '../../../../core/time/period.dart';
import '../../../../core/widgets/app_theme.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/transaction.dart';
import '../../domain/transaction_filter.dart';
import '../sync/sync_banner.dart';
import '../sync/sync_cubit.dart';
import '../transaction_labels.dart';
import '../transaction_tile.dart';
import 'statement_bloc.dart';
import 'statement_filters.dart';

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
  final TextEditingController _search = TextEditingController();

  StatementBloc get _bloc => context.read<StatementBloc>();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    _bloc
      ..add(const StatementQueryChanged(''))
      ..add(
        const StatementFilterChanged(
          types: {},
          statuses: {},
          period: AllTime(),
        ),
      );
  }

  Future<void> _openFilters() async {
    final bloc = _bloc;
    final change = await showModalBottomSheet<StatementFilterChanged>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => StatementFilters(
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
    appBar: AppBar(title: const Text('Extrato')),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('search'),
                  controller: _search,
                  maxLength: TransactionFilter.maxQueryLength,
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    hintText: 'Buscar por descrição',
                    prefixIcon: Icon(Icons.search),
                    counterText: '',
                  ),
                  onChanged: (text) => _bloc.add(StatementQueryChanged(text)),
                ),
              ),
              const SizedBox(width: 4),
              BlocSelector<StatementBloc, StatementState, bool>(
                selector: (state) => state.filter.copyWith(query: '').isActive,
                builder: (context, active) => IconButton(
                  key: const Key('filters'),
                  tooltip: active ? 'Filtros (ativos)' : 'Filtros',
                  onPressed: _openFilters,
                  icon: Badge(
                    isLabelVisible: active,
                    child: const Icon(Icons.tune),
                  ),
                ),
              ),
            ],
          ),
        ),
        SyncBanner(formatters: widget.formatters),
        BlocSelector<StatementBloc, StatementState, TransactionFilter>(
          selector: (state) => state.filter,
          builder: (context, filter) => filter.isActive
              ? _ActiveFilters(
                  filter: filter,
                  periods: widget.periods,
                  formatters: widget.formatters,
                  onClear: _clear,
                )
              : const SizedBox.shrink(),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => context.read<SyncCubit>().refresh(),
            child: NotificationListener<ScrollNotification>(
              onNotification: _onScroll,
              child: BlocConsumer<StatementBloc, StatementState>(
                // Filtro novo começa do topo; os demais mantêm a posição.
                listenWhen: (before, after) => before.filter != after.filter,
                listener: (context, _) {
                  final scroll = PrimaryScrollController.maybeOf(context);
                  if (scroll != null && scroll.hasClients) scroll.jumpTo(0);
                },
                builder: (context, state) => CustomScrollView(
                  key: const PageStorageKey('statement'),
                  primary: true,
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: _slivers(context, state),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  List<Widget> _slivers(BuildContext context, StatementState state) {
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
                  icon: Icons.search_off,
                  title: 'Nenhum resultado',
                  message: 'Nenhuma transação corresponde aos filtros.',
                  actionLabel: 'Limpar filtros',
                  onAction: _clear,
                )
              : const MessageView(
                  icon: Icons.receipt_long_outlined,
                  title: 'Nenhuma transação ainda',
                  message: 'Suas movimentações vão aparecer aqui.',
                ),
        ),
      ];
    }

    final rows = _rows(state.items);
    return [
      if (failure != null)
        box(
          NoticeBanner(
            icon: Icons.error_outline,
            message: failureMessage(failure),
          ),
        ),
      SliverList.builder(
        itemCount: rows.length,
        itemBuilder: (context, index) => switch (rows[index]) {
          final CalendarDate day => _DayHeader(
            widget.formatters.dayHeader(day, widget.periods.today),
          ),
          final Transaction item => TransactionTile(
            key: ValueKey(item.id),
            transaction: item,
            formatters: widget.formatters,
            onTap: () => widget.onOpenTransaction(item),
          ),
          _ => const SizedBox.shrink(),
        },
      ),
      box(
        _ListEnd(
          state: state,
          onRetry: () => _bloc.add(const StatementNextPageRequested()),
        ),
      ),
    ];
  }

  /// Intercala cabeçalhos de dia (fuso local) e transações.
  List<Object> _rows(List<Transaction> items) {
    final rows = <Object>[];
    CalendarDate? current;
    for (final item in items) {
      final day = widget.periods.zone.dateOf(item.occurredAt);
      if (day != current) rows.add(current = day);
      rows.add(item);
    }
    return rows;
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
      child: Text(
        label,
        style: context.texts.labelLarge?.copyWith(color: context.colors.muted),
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
          ? TextButton(
              onPressed: onRetry,
              child: const Text('Falha ao carregar mais. Tentar novamente'),
            )
          : state.hasMore
          ? const CircularProgressIndicator(semanticsLabel: 'Carregando mais')
          : Text(
              'Fim do extrato',
              style: TextStyle(color: context.colors.muted),
            ),
    ),
  );
}

class _ActiveFilters extends StatelessWidget {
  const _ActiveFilters({
    required this.filter,
    required this.periods,
    required this.formatters,
    required this.onClear,
  });

  final TransactionFilter filter;
  final PeriodResolver periods;
  final Formatters formatters;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final span = periods.span(filter.period);
    final parts = [
      ...filter.types.map((type) => type.label),
      ...filter.statuses.map((status) => status.label),
      if (span != null)
        '${formatters.date(span.first)} a ${formatters.date(span.last)}',
      if (filter.query.isNotEmpty) '"${filter.query}"',
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 12, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              parts.join(' · '),
              style: context.texts.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          TextButton(onPressed: onClear, child: const Text('Limpar')),
        ],
      ),
    );
  }
}
