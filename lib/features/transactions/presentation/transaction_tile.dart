import 'package:material_ui/material_ui.dart';

import '../../../core/format/formatters.dart';
import '../../../core/widgets/app_theme.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/state_views.dart';
import '../domain/transaction.dart';
import 'transaction_labels.dart';
import '../../../l10n/l10n.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    required this.transaction,
    required this.formatters,
    required this.onTap,
    this.hidden = false,
    this.dateLabel,
    super.key,
  });

  final Transaction transaction;
  final Formatters formatters;
  final VoidCallback onTap;
  final bool hidden;

  /// Dia, quando a lista não é agrupada por data.
  final String? dateLabel;

  @override
  Widget build(BuildContext context) {
    final tx = transaction;
    final colors = context.colors;
    final isCredit = tx.type == TransactionType.credit;
    final day = dateLabel;

    return Pressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.gutter,
          vertical: 12,
        ),
        child: Row(
          children: [
            _Avatar(transaction: tx),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tx.description,
                    style: context.texts.bodyLarge,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      tx.status.labelIn(context.l10n),
                      ?day,
                      formatters.time(tx.occurredAt),
                    ].join(' · '),
                    // Ícone e sinal mostram a direção; aqui ela é falada.
                    semanticsLabel: [
                      tx.type.labelIn(context.l10n),
                      tx.status.labelIn(context.l10n),
                      ?day,
                      formatters.time(tx.occurredAt),
                    ].join(', '),
                    style: context.texts.bodySmall?.copyWith(
                      color: colors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.36,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: PrivateText(
                  formatters.signedMoney(tx.amount, isCredit: isCredit),
                  hidden: hidden,
                  style: context.texts.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: tx.status.isVoid
                        ? colors.muted
                        : isCredit
                        ? colors.income
                        : colors.text,
                    decoration: tx.status.isVoid && !hidden
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Categoria, com selo da direção do dinheiro.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.transaction});

  final Transaction transaction;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isCredit = transaction.type == TransactionType.credit;
    return SizedBox.square(
      dimension: 50,
      child: Stack(
        children: [
          IconTile(
            icon: transaction.category.icon,
            background: isCredit ? colors.incomeSurface : colors.surface,
            foreground: isCredit ? colors.income : colors.text,
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 21,
              height: 21,
              decoration: BoxDecoration(
                color: isCredit ? colors.income : colors.muted,
                shape: BoxShape.circle,
                border: Border.all(color: colors.background, width: 2),
              ),
              child: Icon(
                transaction.type.icon,
                size: 12,
                color: colors.background,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
