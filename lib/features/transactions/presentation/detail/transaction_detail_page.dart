import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/format/formatters.dart';
import '../../../../core/widgets/app_icons.dart';
import '../../../../core/widgets/app_theme.dart';
import '../../../../core/widgets/kit.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/transaction.dart';
import '../transaction_labels.dart';
import 'transaction_detail_cubit.dart';

class TransactionDetailPage extends StatelessWidget {
  const TransactionDetailPage({
    required this.formatters,
    required this.onOpenSimilar,
    super.key,
  });

  final Formatters formatters;

  /// Abre o extrato com transações de mesma descrição.
  final ValueChanged<Transaction> onOpenSimilar;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.colors.surface,
    body: Column(
      children: [
        const PageHeader(title: 'Comprovante'),
        Expanded(
          child: BlocBuilder<TransactionDetailCubit, TransactionDetailState>(
            builder: (context, state) => SingleChildScrollView(
              child: switch (state) {
                DetailLoading() => const SkeletonList(),
                DetailNotFound() => const MessageView(
                  icon: AppIcons.searchEmpty,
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
                  onOpenSimilar: () => onOpenSimilar(transaction),
                ),
              },
            ),
          ),
        ),
      ],
    ),
  );
}

class _Receipt extends StatelessWidget {
  const _Receipt({
    required this.transaction,
    required this.formatters,
    required this.onOpenSimilar,
  });

  final Transaction transaction;
  final Formatters formatters;
  final VoidCallback onOpenSimilar;

  List<(String, String)> get _fields {
    final tx = transaction;
    final trade = tx.trade;
    final counterparty = tx.counterparty;
    return [
      ('Tipo', tx.type.label),
      ('Data e hora', formatters.dateTime(tx.occurredAt)),
      ('Categoria', tx.category.label),
      ('Forma', methodLabel(tx.method)),
      if (counterparty != null) ('Origem/destino', counterparty),
      if (trade != null) ...[
        ('Quantidade', formatters.quantity(trade.quantity)),
        ('Preço unitário', formatters.money(trade.unitPrice)),
      ],
      ('Identificador', tx.id),
    ];
  }

  String get _amount => formatters.signedMoney(
    transaction.amount,
    isCredit: transaction.type == TransactionType.credit,
  );

  String get _asText => [
    'AdrianoBank: comprovante',
    transaction.description,
    _amount,
    'Status: ${transaction.status.label}',
    for (final (label, value) in _fields) '$label: $value',
  ].join('\n');

  @override
  Widget build(BuildContext context) {
    final tx = transaction;
    final colors = context.colors;
    final isCredit = tx.type == TransactionType.credit;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Column(
        children: [
          ClipPath(
            clipper: const _TornEdge(),
            child: Container(
              width: double.infinity,
              color: colors.background,
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 36),
              child: Column(
                children: [
                  IconTile(
                    icon: tx.category.icon,
                    size: 60,
                    background: isCredit
                        ? colors.incomeSurface
                        : colors.surface,
                    foreground: isCredit ? colors.income : colors.text,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    tx.description,
                    textAlign: TextAlign.center,
                    style: context.texts.bodyLarge,
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _amount,
                      style: context.texts.displaySmall?.copyWith(
                        color: tx.status.isVoid
                            ? colors.muted
                            : isCredit
                            ? colors.income
                            : colors.text,
                        decoration: tx.status.isVoid
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _Status(transaction: tx),
                  const SizedBox(height: 12),
                  for (final (label, value) in _fields)
                    _Field(label: label, value: value),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          AppButton(
            key: const Key('copy'),
            icon: AppIcons.copy,
            label: 'Copiar identificador',
            onTap: () =>
                copyToClipboard(context, tx.id, 'Identificador copiado'),
          ),
          const SizedBox(height: 10),
          AppButton(
            icon: AppIcons.statement,
            label: 'Copiar comprovante',
            tone: ButtonTone.outline,
            onTap: () =>
                copyToClipboard(context, _asText, 'Comprovante copiado'),
          ),
          const SizedBox(height: 4),
          LinkButton(label: 'Ver transações parecidas', onTap: onOpenSimilar),
        ],
      ),
    );
  }
}

class _Status extends StatelessWidget {
  const _Status({required this.transaction});

  final Transaction transaction;

  @override
  Widget build(BuildContext context) {
    final status = transaction.status;
    final colors = context.colors;
    final fill = switch (status) {
      TransactionStatus.completed => colors.incomeSurface,
      TransactionStatus.pending || TransactionStatus.unknown => colors.warning,
      TransactionStatus.failed || TransactionStatus.refunded => colors.surface,
    };
    return MergeSemantics(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(status.icon, size: 22, color: colors.text),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(status.label, style: context.texts.labelMedium),
                  Text(
                    statusExplanation(transaction),
                    style: context.texts.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: context.texts.bodySmall?.copyWith(
                color: context.colors.muted,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: context.texts.labelMedium,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Cantos macios em cima e borda serrilhada embaixo, como papel destacado.
class _TornEdge extends CustomClipper<Path> {
  const _TornEdge();

  static const _tooth = 14.0;
  static const _depth = 7.0;

  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(0, AppTheme.radius)
      ..quadraticBezierTo(0, 0, AppTheme.radius, 0)
      ..lineTo(size.width - AppTheme.radius, 0)
      ..quadraticBezierTo(size.width, 0, size.width, AppTheme.radius)
      ..lineTo(size.width, size.height);
    final teeth = (size.width / _tooth).round();
    final step = size.width / teeth;
    for (var i = teeth; i > 0; i--) {
      path
        ..lineTo((i - 0.5) * step, size.height - _depth)
        ..lineTo((i - 1) * step, size.height);
    }
    return path..close();
  }

  @override
  bool shouldReclip(_TornEdge old) => false;
}
