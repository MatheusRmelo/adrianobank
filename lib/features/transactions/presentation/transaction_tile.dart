import 'package:material_ui/material_ui.dart';

import '../../../core/format/formatters.dart';
import '../../../core/widgets/app_theme.dart';
import '../../../core/widgets/state_views.dart';
import '../domain/transaction.dart';
import 'transaction_labels.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    required this.transaction,
    required this.formatters,
    required this.onTap,
    this.hidden = false,
    this.showDate = false,
    super.key,
  });

  final Transaction transaction;
  final Formatters formatters;
  final VoidCallback onTap;
  final bool hidden;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final tx = transaction;
    final isCredit = tx.type == TransactionType.credit;
    final color = isCredit ? context.colors.income : context.colors.expense;
    final inactive =
        tx.status == TransactionStatus.failed ||
        tx.status == TransactionStatus.refunded;
    final when = showDate
        ? formatters.dateTime(tx.occurredAt)
        : formatters.time(tx.occurredAt);

    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor:
                    context.theme.colorScheme.surfaceContainerHighest,
                child: Icon(tx.type.icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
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
                      '${tx.type.label} · ${tx.status.label} · $when',
                      style: context.texts.bodySmall?.copyWith(
                        color: context.colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                flex: 0,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.4,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: PrivateText(
                      formatters.signedMoney(tx.amount, isCredit: isCredit),
                      hidden: hidden,
                      style: context.texts.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: inactive ? context.colors.muted : color,
                        decoration: inactive && !hidden
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
