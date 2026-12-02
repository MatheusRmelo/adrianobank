import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/format/formatters.dart';
import '../../../../core/share/image_sharer.dart';
import '../../../../core/widgets/app_icons.dart';
import '../../../../core/widgets/app_theme.dart';
import '../../../../core/widgets/kit.dart';
import '../../../../core/widgets/loading.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../preferences/presentation/preferences_cubit.dart';
import '../../../preferences/presentation/privacy.dart';
import '../../domain/transaction.dart';
import '../transaction_labels.dart';
import 'transaction_detail_cubit.dart';
import '../../../../l10n/l10n.dart';

class TransactionDetailPage extends StatelessWidget {
  const TransactionDetailPage({
    required this.formatters,
    required this.sharer,
    required this.onOpenSimilar,
    super.key,
  });

  final Formatters formatters;
  final ImageSharer sharer;

  /// Abre o extrato com transações de mesma descrição.
  final ValueChanged<Transaction> onOpenSimilar;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.colors.surface,
    body: Column(
      children: [
        PageHeader(
          title: context.l10n.receiptTitle,
          trailing: const PrivacyButton(),
        ),
        Expanded(
          child: BlocBuilder<TransactionDetailCubit, TransactionDetailState>(
            builder: (context, state) => LoadingGate(
              loading: state is DetailLoading,
              child: SingleChildScrollView(
                child: switch (state) {
                  DetailLoading() => const SkeletonList(),
                  DetailNotFound() => MessageView(
                    icon: AppIcons.searchEmpty,
                    title: context.l10n.txNotFoundTitle,
                    message: context.l10n.txNotFoundMessage,
                  ),
                  DetailFailure(:final failure) => MessageView.failure(
                    failure,
                    onRetry: context.read<TransactionDetailCubit>().load,
                  ),
                  DetailReady(:final transaction) => _Receipt(
                    transaction: transaction,
                    formatters: formatters,
                    sharer: sharer,
                    onOpenSimilar: () => onOpenSimilar(transaction),
                  ),
                },
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _Receipt extends StatefulWidget {
  const _Receipt({
    required this.transaction,
    required this.formatters,
    required this.sharer,
    required this.onOpenSimilar,
  });

  final Transaction transaction;
  final Formatters formatters;
  final ImageSharer sharer;
  final VoidCallback onOpenSimilar;

  @override
  State<_Receipt> createState() => _ReceiptState();
}

class _ReceiptState extends State<_Receipt> {
  final GlobalKey _capture = GlobalKey();
  final GlobalKey _shareButton = GlobalKey();
  bool _sharing = false;

  Transaction get transaction => widget.transaction;

  Formatters get formatters => widget.formatters;

  /// A imagem só sai com os valores visíveis: o bloqueio vale aqui também.
  Future<void> _share() async {
    if (_sharing) return;
    _sharing = true;
    try {
      final auth = await context.read<PreferencesCubit>().setHideBalance(
        hide: false,
      );
      if (!mounted || !reportAuth(context, auth)) return;
      // Espera o quadro com os valores antes de capturar.
      await WidgetsBinding.instance.endOfFrame;
      final bytes = await _render();
      if (!mounted) return;
      final box = _shareButton.currentContext?.findRenderObject();
      final shared =
          bytes != null &&
          await widget.sharer.sharePng(
            bytes,
            context.l10n.receiptFile(transaction.id),
            origin: box is RenderBox
                ? box.localToGlobal(Offset.zero) & box.size
                : null,
          );
      if (!shared && mounted) {
        showToast(context, context.l10n.shareFailed, icon: AppIcons.error);
      }
    } finally {
      _sharing = false;
    }
  }

  Future<Uint8List?> _render() async {
    final boundary = _capture.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary) return null;
    final image = await boundary.toImage(pixelRatio: 3);
    try {
      final data = await image.toByteData(format: ImageByteFormat.png);
      return data?.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  /// Rótulo, valor e se é sensível.
  List<(String, String, bool)> _fields(L10n l10n) {
    final tx = transaction;
    final trade = tx.trade;
    final counterparty = tx.counterparty;
    return [
      (l10n.fieldType, tx.type.labelIn(l10n), false),
      (l10n.fieldDateTime, formatters.dateTime(tx.occurredAt), false),
      (l10n.fieldCategory, tx.category.labelIn(l10n), false),
      (l10n.fieldMethod, methodLabel(l10n, tx.method), false),
      if (counterparty != null) (l10n.fieldCounterparty, counterparty, false),
      if (trade != null) ...[
        (l10n.fieldQuantity, formatters.quantity(trade.quantity), true),
        (l10n.fieldUnitPrice, formatters.money(trade.unitPrice), true),
      ],
      (l10n.fieldId, tx.id, false),
    ];
  }

  String get _amount => formatters.signedMoney(
    transaction.amount,
    isCredit: transaction.type == TransactionType.credit,
  );

  @override
  Widget build(BuildContext context) {
    final tx = transaction;
    final colors = context.colors;
    final isCredit = tx.type == TransactionType.credit;
    final hidden = context.select<PreferencesCubit, bool>(
      (cubit) => cubit.state.hideBalance,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Column(
        children: [
          RepaintBoundary(
            key: _capture,
            child: ColoredBox(
              color: colors.surface,
              child: ClipPath(
                clipper: const _TornEdge(),
                child: Container(
                  width: double.infinity,
                  color: colors.background,
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 36),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Assinatura na imagem compartilhada.
                          BrandMark(size: 18, color: colors.brand),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'AdrianoBank',
                              style: context.texts.labelMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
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
                        child: PrivateText(
                          _amount,
                          hidden: hidden,
                          style: context.texts.displaySmall?.copyWith(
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
                      const SizedBox(height: 20),
                      _Status(transaction: tx),
                      const SizedBox(height: 12),
                      for (final (label, value, sensitive) in _fields(
                        context.l10n,
                      ))
                        _Field(
                          label: label,
                          value: value,
                          hidden: sensitive && hidden,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          AppButton(
            key: _shareButton,
            icon: AppIcons.share,
            label: context.l10n.shareReceipt,
            onTap: () => unawaited(_share()),
          ),
          const SizedBox(height: 10),
          AppButton(
            key: const Key('copy'),
            icon: AppIcons.copy,
            label: context.l10n.copyId,
            tone: ButtonTone.outline,
            onTap: () => copyToClipboard(context, tx.id, context.l10n.idCopied),
          ),
          const SizedBox(height: 4),
          LinkButton(
            label: context.l10n.similarTransactions,
            onTap: widget.onOpenSimilar,
          ),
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
                  Text(
                    status.labelIn(context.l10n),
                    style: context.texts.labelMedium,
                  ),
                  Text(
                    statusExplanation(context.l10n, transaction),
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
  const _Field({
    required this.label,
    required this.value,
    required this.hidden,
  });

  final String label;
  final String value;
  final bool hidden;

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
            child: PrivateText(
              value,
              hidden: hidden,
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
