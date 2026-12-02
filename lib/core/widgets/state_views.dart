import 'package:material_ui/material_ui.dart';

import '../error/failure.dart';
import 'app_icons.dart';
import 'app_theme.dart';
import 'kit.dart';
import '../../l10n/l10n.dart';

String failureMessage(BuildContext context, Failure failure) =>
    failureText(context.l10n, failure);

String failureText(L10n l10n, Failure failure) => switch (failure) {
  NetworkFailure() => l10n.failureNetwork,
  TimeoutFailure() => l10n.failureTimeout,
  RateLimitFailure(retryAfter: final wait?) => l10n.failureRateLimitWait(
    wait.inSeconds,
  ),
  RateLimitFailure() => l10n.failureRateLimit,
  UnauthorizedFailure() => l10n.failureUnauthorized,
  InsecureConnectionFailure() => l10n.failureInsecure,
  ServerFailure() => l10n.failureServer,
  InvalidDataFailure() => l10n.failureInvalidData,
  CacheFailure() => l10n.failureCache,
  CancelledFailure() => l10n.failureCancelled,
  UnexpectedFailure() => l10n.failureUnexpected,
};

/// Estado de tela inteira: vazio, erro ou sem conexão.
class MessageView extends StatelessWidget {
  const MessageView({
    required IconData this.icon,
    required String this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  }) : failure = null;

  /// Textos resolvidos no build, no idioma do aparelho.
  const MessageView.failure(
    Failure this.failure, {
    VoidCallback? onRetry,
    super.key,
  }) : icon = null,
       title = null,
       message = null,
       actionLabel = null,
       onAction = onRetry;

  final IconData? icon;
  final Failure? failure;
  final String? title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = this.failure;
    final icon =
        this.icon ??
        (failure is NetworkFailure ? AppIcons.offline : AppIcons.error);
    final title =
        this.title ??
        (failure is NetworkFailure ? l10n.offlineTitle : l10n.loadFailedTitle);
    final message =
        this.message ?? (failure == null ? null : failureText(l10n, failure));
    final label = actionLabel ?? (failure == null ? null : l10n.retry);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconTile(icon: icon, size: 72),
          const SizedBox(height: 20),
          Text(
            title,
            style: context.texts.titleLarge,
            textAlign: TextAlign.center,
          ),
          if (message != null) ...[
            const SizedBox(height: 6),
            Text(
              message,
              style: context.texts.bodyMedium?.copyWith(
                color: context.colors.muted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          if (label != null && onAction != null) ...[
            const SizedBox(height: 24),
            AppButton(label: label, onTap: onAction, expand: false),
          ],
        ],
      ),
    );
  }
}

/// Esqueleto estático: sem animação, não gasta quadros nem distrai.
class SkeletonList extends StatelessWidget {
  const SkeletonList({this.count = 6, super.key});

  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.loading,
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          for (var i = 0; i < count; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Row(
                children: [
                  _block(context, 46, 46, 16),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _block(context, 150, 14, 7),
                        const SizedBox(height: 8),
                        _block(context, 90, 12, 6),
                      ],
                    ),
                  ),
                  _block(context, 64, 14, 7),
                ],
              ),
            ),
        ],
      ),
    ),
  );

  Widget _block(BuildContext context, double w, double h, double radius) =>
      Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
}

class NoticeBanner extends StatelessWidget {
  const NoticeBanner({required this.icon, required this.message, super.key});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colors.warning,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: context.colors.text),
          const SizedBox(width: 12),
          Expanded(child: Text(message, style: context.texts.bodySmall)),
        ],
      ),
    ),
  );
}

/// Valor que some da tela e também do leitor de tela.
class PrivateText extends StatelessWidget {
  const PrivateText(
    this.text, {
    required this.hidden,
    this.style,
    this.textAlign,
    super.key,
  });

  final String text;
  final bool hidden;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text(
    hidden ? '••••••' : text,
    semanticsLabel: hidden ? context.l10n.hiddenValue : null,
    style: style,
    textAlign: textAlign,
  );
}
