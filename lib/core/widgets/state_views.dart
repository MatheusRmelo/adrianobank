import 'package:material_ui/material_ui.dart';

import '../error/failure.dart';
import 'app_theme.dart';

String failureMessage(Failure failure) => switch (failure) {
  NetworkFailure() => 'Sem conexão com a internet.',
  TimeoutFailure() => 'A resposta demorou demais.',
  RateLimitFailure(retryAfter: final wait?) =>
    'Muitas consultas em pouco tempo. Tente em ${wait.inSeconds} s.',
  RateLimitFailure() => 'Muitas consultas em pouco tempo. Aguarde um pouco.',
  UnauthorizedFailure() => 'Acesso ao serviço não autorizado.',
  ServerFailure() => 'O serviço está indisponível no momento.',
  InvalidDataFailure() => 'Recebemos uma resposta inesperada.',
  CacheFailure() => 'Não foi possível ler os dados do aparelho.',
  CancelledFailure() => 'Consulta cancelada.',
  UnexpectedFailure() => 'Algo deu errado.',
};

/// Estado de tela inteira: vazio, erro ou sem conexão.
class MessageView extends StatelessWidget {
  const MessageView({
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  factory MessageView.failure(
    Failure failure, {
    VoidCallback? onRetry,
    Key? key,
  }) => MessageView(
    key: key,
    icon: failure is NetworkFailure
        ? Icons.cloud_off_outlined
        : Icons.error_outline,
    title: failure is NetworkFailure
        ? 'Você está sem conexão'
        : 'Não foi possível carregar',
    message: failureMessage(failure),
    actionLabel: 'Tentar novamente',
    onAction: onRetry,
  );

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    final label = actionLabel;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: context.colors.muted),
          const SizedBox(height: 16),
          Text(
            title,
            style: context.texts.titleMedium,
            textAlign: TextAlign.center,
          ),
          if (message != null) ...[
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(color: context.colors.muted),
              textAlign: TextAlign.center,
            ),
          ],
          if (label != null && onAction != null) ...[
            const SizedBox(height: 24),
            FilledButton(onPressed: onAction, child: Text(label)),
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
    label: 'Carregando',
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          for (var i = 0; i < count; i++)
            Container(
              height: 56,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: context.theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppTheme.radius),
              ),
            ),
        ],
      ),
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
      margin: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colors.warning,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(message, style: context.texts.bodySmall)),
        ],
      ),
    ),
  );
}

/// Valor que some da tela e também do leitor de tela.
class PrivateText extends StatelessWidget {
  const PrivateText(this.text, {required this.hidden, this.style, super.key});

  final String text;
  final bool hidden;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text(
    hidden ? '••••••' : text,
    semanticsLabel: hidden ? 'Valor oculto' : null,
    style: style,
  );
}
