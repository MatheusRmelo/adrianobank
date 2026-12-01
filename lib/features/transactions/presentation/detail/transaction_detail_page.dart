import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/format/formatters.dart';
import '../../../../core/widgets/app_theme.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/transaction.dart';
import '../transaction_labels.dart';
import 'transaction_detail_cubit.dart';

class TransactionDetailPage extends StatelessWidget {
  const TransactionDetailPage({required this.formatters, super.key});

  final Formatters formatters;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detalhes')),
    body: BlocBuilder<TransactionDetailCubit, TransactionDetailState>(
      builder: (context, state) => SingleChildScrollView(
        child: switch (state) {
          DetailLoading() => const SkeletonList(),
          DetailNotFound() => const MessageView(
            icon: Icons.search_off,
            title: 'Transação não encontrada',
            message: 'Ela pode ter sido removida na última atualização.',
          ),
          DetailFailure(:final failure) => MessageView.failure(
            failure,
            onRetry: context.read<TransactionDetailCubit>().load,
          ),
          DetailReady(:final transaction) => _Receipt(
            transaction: transaction,
            formatters: formatters,
          ),
        },
      ),
    ),
  );
}

class _Receipt extends StatelessWidget {
  const _Receipt({required this.transaction, required this.formatters});

  final Transaction transaction;
  final Formatters formatters;

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: transaction.id));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Identificador copiado')));
  }

  @override
  Widget build(BuildContext context) {
    final tx = transaction;
    final trade = tx.trade;
    final counterparty = tx.counterparty;
    final isCredit = tx.type == TransactionType.credit;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tx.description,
            style: context.texts.titleMedium?.copyWith(
              color: context.colors.muted,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              formatters.signedMoney(tx.amount, isCredit: isCredit),
              style: context.texts.displaySmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: tx.status.isVoid
                    ? context.colors.muted
                    : isCredit
                    ? context.colors.income
                    : context.colors.expense,
                decoration: tx.status.isVoid
                    ? TextDecoration.lineThrough
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 24),
          _Field('Tipo', tx.type.label, icon: tx.type.icon),
          _Field('Status', tx.status.label, icon: tx.status.icon),
          _Field('Data e hora', formatters.dateTime(tx.occurredAt)),
          _Field('Categoria', tx.category.label),
          _Field('Forma', methodLabel(tx.method)),
          if (counterparty != null) _Field('Origem/destino', counterparty),
          if (trade != null) ...[
            _Field('Quantidade', formatters.quantity(trade.quantity)),
            _Field(
              'Preço unitário na operação',
              formatters.money(trade.unitPrice),
            ),
          ],
          _Field('Identificador', tx.id),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const Key('copy'),
              onPressed: () => _copy(context),
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('Copiar identificador'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field(this.label, this.value, {this.icon});

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: context.texts.bodySmall?.copyWith(
              color: context.colors.muted,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18),
                const SizedBox(width: 8),
              ],
              Expanded(child: Text(value, style: context.texts.bodyLarge)),
            ],
          ),
        ],
      ),
    ),
  );
}
