import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/formatters.dart';
import '../../../core/money/money.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_theme.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/loading.dart';
import '../../../core/widgets/state_views.dart';
import '../../preferences/presentation/preferences_cubit.dart';
import '../../preferences/presentation/privacy.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/presentation/transaction_labels.dart';
import '../domain/budget.dart';
import 'budget_card.dart';
import 'budget_cubit.dart';
import 'money_input.dart';
import '../../../l10n/l10n.dart';

class BudgetsPage extends StatelessWidget {
  const BudgetsPage({
    required this.formatters,
    required this.onOpenSpending,
    super.key,
  });

  final Formatters formatters;

  /// Abre o extrato do mês naquela categoria.
  final ValueChanged<TransactionCategory> onOpenSpending;

  Future<void> _edit(BuildContext context, TransactionCategory category) async {
    final cubit = context.read<BudgetCubit>();
    final status = cubit.state.of(category);
    final hidden = context.read<PreferencesCubit>().state.hideBalance;
    final edit = await showAppSheet<_Edit>(
      context,
      (_) => _BudgetSheet(
        category: category,
        // Com valores ocultos o limite atual não é revelado.
        initial: hidden ? null : status?.limit,
        exists: status != null,
        formatters: formatters,
      ),
    );
    if (edit == null || !context.mounted) return;
    final failure = await cubit.setLimit(category, edit.limit);
    if (!context.mounted) return;
    showToast(
      context,
      failure != null
          ? failureMessage(context, failure)
          : edit.limit == null
          ? context.l10n.limitRemoved
          : context.l10n.limitSaved,
      icon: failure != null ? AppIcons.error : AppIcons.done,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hidden = context.select<PreferencesCubit, bool>(
      (cubit) => cubit.state.hideBalance,
    );
    return Scaffold(
      body: Column(
        children: [
          PageHeader(
            title: context.l10n.monthBudgets,
            trailing: const PrivacyButton(),
          ),
          Expanded(
            child: BlocBuilder<BudgetCubit, BudgetState>(
              builder: (context, state) => LoadingGate(
                loading: state.items == null && state.failure == null,
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 32),
                  children: _content(context, state, hidden),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _content(BuildContext context, BudgetState state, bool hidden) {
    final items = state.items;
    final failure = state.failure;
    if (items == null) {
      return [
        if (failure == null)
          const SkeletonList()
        else
          MessageView.failure(
            failure,
            onRetry: context.read<BudgetCubit>().refresh,
          ),
      ];
    }
    final unset = BudgetRules.categories.where((c) => state.of(c) == null);
    return [
      if (failure != null)
        NoticeBanner(
          icon: AppIcons.error,
          message: failureMessage(context, failure),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
        child: Text(
          context.l10n.budgetsHelp(BudgetStatus.nearPercent),
          style: context.texts.bodySmall?.copyWith(color: context.colors.muted),
        ),
      ),
      for (final item in items)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
          child: _BudgetItem(
            status: item,
            formatters: formatters,
            hidden: hidden,
            onEdit: () => unawaited(_edit(context, item.category)),
            onOpen: () => onOpenSpending(item.category),
          ),
        ),
      if (unset.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
          child: SectionTitle(context.l10n.createLimit),
        ),
        for (final category in unset)
          Pressable(
            onTap: () => unawaited(_edit(context, category)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  IconTile(icon: category.icon, size: 42),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      category.labelIn(context.l10n),
                      style: context.texts.bodyLarge,
                    ),
                  ),
                  Icon(AppIcons.next, size: 18, color: context.colors.muted),
                ],
              ),
            ),
          ),
      ],
    ];
  }
}

class _BudgetItem extends StatelessWidget {
  const _BudgetItem({
    required this.status,
    required this.formatters,
    required this.hidden,
    required this.onEdit,
    required this.onOpen,
  });

  final BudgetStatus status;
  final Formatters formatters;
  final bool hidden;
  final VoidCallback onEdit;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconTile(icon: status.category.icon, size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    status.category.labelIn(context.l10n),
                    style: context.texts.bodyLarge,
                  ),
                  BudgetAmount(status, formatters, hidden: hidden),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        BudgetBar(status),
        const SizedBox(height: 8),
        Text(
          status.describe(context.l10n, formatters, hidden: hidden),
          style: context.texts.labelMedium,
        ),
        Wrap(
          children: [
            LinkButton(label: context.l10n.seeSpending, onTap: onOpen),
            LinkButton(label: context.l10n.change, onTap: onEdit),
          ],
        ),
      ],
    ),
  );
}

/// `limit` nulo remove.
class _Edit {
  const _Edit(this.limit);

  final Money? limit;
}

class _BudgetSheet extends StatefulWidget {
  const _BudgetSheet({
    required this.category,
    required this.initial,
    required this.exists,
    required this.formatters,
  });

  final TransactionCategory category;
  final Money? initial;
  final bool exists;
  final Formatters formatters;

  @override
  State<_BudgetSheet> createState() => _BudgetSheetState();
}

class _BudgetSheetState extends State<_BudgetSheet> {
  late final TextEditingController _amount = TextEditingController(
    text: widget.formatters.money(widget.initial ?? Money.zero),
  );
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    final limit = MoneyInputFormatter.parse(_amount.text);
    if (BudgetRules.isValid(limit)) {
      Navigator.pop(context, _Edit(limit));
      return;
    }
    setState(
      () => _error = limit.isZero
          ? context.l10n.limitTooLow
          : context.l10n.limitTooHigh(
              widget.formatters.money(BudgetRules.maxLimit),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.limitFor(widget.category.labelIn(context.l10n)),
            style: context.texts.titleLarge,
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('limit'),
            controller: _amount,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [MoneyInputFormatter(widget.formatters)],
            style: context.texts.headlineMedium,
            cursorColor: colors.brand,
            decoration: InputDecoration(
              labelText: context.l10n.perMonth,
              labelStyle: context.texts.bodySmall?.copyWith(
                color: colors.muted,
              ),
              errorText: _error,
              errorStyle: context.texts.bodySmall?.copyWith(
                color: colors.danger,
              ),
              filled: true,
              fillColor: colors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTheme.radius),
                borderSide: BorderSide.none,
              ),
            ),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 16),
          AppButton(label: context.l10n.saveLimit, onTap: _save),
          if (widget.exists)
            Center(
              child: LinkButton(
                label: context.l10n.removeLimit,
                color: colors.danger,
                onTap: () => Navigator.pop(context, const _Edit(null)),
              ),
            ),
        ],
      ),
    );
  }
}
