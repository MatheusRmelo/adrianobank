import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import '../../l10n/l10n.dart';

/// Tempo mínimo do carregamento ao entrar numa tela. Sem um ancestral, é zero:
/// testes de widget não esperam nem deixam timers pendentes.
class LoadingTimings extends InheritedWidget {
  const LoadingTimings({
    required this.minimum,
    required super.child,
    super.key,
  });

  /// Entre 0,5 s e 1 s: curto para não atrasar, longo para não piscar.
  static const app = Duration(milliseconds: 600);

  final Duration minimum;

  static Duration minimumOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LoadingTimings>()?.minimum ??
      Duration.zero;

  @override
  bool updateShouldNotify(LoadingTimings oldWidget) =>
      minimum != oldWidget.minimum;
}

/// Arco girando nas cores da marca.
class AppSpinner extends StatefulWidget {
  const AppSpinner({this.size = 30, super.key});

  final double size;

  @override
  State<AppSpinner> createState() => _AppSpinnerState();
}

class _AppSpinnerState extends State<AppSpinner>
    with SingleTickerProviderStateMixin {
  late final _turns = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Movimento reduzido: o arco fica parado.
    if (MediaQuery.disableAnimationsOf(context)) {
      _turns.stop();
    } else if (!_turns.isAnimating) {
      unawaited(_turns.repeat());
    }
  }

  @override
  void dispose() {
    _turns.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      label: context.l10n.loading,
      liveRegion: true,
      child: RotationTransition(
        turns: _turns,
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _ArcPainter(track: colors.border, arc: colors.brand),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter({required this.track, required this.arc});

  final Color track;
  final Color arc;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 3.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawArc(rect, 0, math.pi * 2, false, paint..color = track)
      ..drawArc(rect, -math.pi / 2, math.pi * 0.6, false, paint..color = arc);
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.track != track || old.arc != arc;
}

/// Ao entrar, mostra o [AppSpinner] por [LoadingTimings] (ou enquanto
/// [loading]) e depois revela o conteúdo. O conteúdo fica montado por baixo:
/// estado e rolagem não se perdem.
class LoadingGate extends StatefulWidget {
  const LoadingGate({
    required this.child,
    this.loading = false,
    this.entry = 0,
    this.slideFrom = 0,
    super.key,
  });

  final Widget child;

  /// Carregamento real; o mínimo vale mesmo se ele terminar antes.
  final bool loading;

  /// Mudar o valor repete a entrada (ex.: ao voltar para uma aba).
  final int entry;

  /// -1 entra pela esquerda, 1 pela direita, 0 só aparece.
  final double slideFrom;

  @override
  State<LoadingGate> createState() => _LoadingGateState();
}

class _LoadingGateState extends State<LoadingGate>
    with SingleTickerProviderStateMixin {
  late final _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  );
  late final _curve = CurvedAnimation(
    parent: _reveal,
    curve: Curves.easeOutCubic,
  );
  Timer? _hold;
  bool _started = false;

  bool get _holding => _hold?.isActive ?? false;

  /// Conteúdo ainda não revelado: o indicador ocupa o lugar dele.
  bool get _waiting => _reveal.status == AnimationStatus.dismissed;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _enter();
    }
  }

  @override
  void didUpdateWidget(LoadingGate old) {
    super.didUpdateWidget(old);
    if (old.entry != widget.entry) {
      _enter();
    } else if (old.loading && !widget.loading && !_holding && _waiting) {
      _show();
    }
  }

  void _enter() {
    _hold?.cancel();
    final minimum = LoadingTimings.minimumOf(context);
    if (minimum == Duration.zero) {
      // Sem espera (testes): conteúdo direto, só com a transição de aba.
      widget.slideFrom == 0 ? _reveal.value = 1 : _show(from: 0);
      return;
    }
    _reveal.value = 0;
    _hold = Timer(minimum, () {
      if (mounted && !widget.loading) setState(_show);
    });
  }

  void _show({double? from}) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _reveal.value = 1;
    } else {
      unawaited(_reveal.forward(from: from));
    }
  }

  @override
  void dispose() {
    _hold?.cancel();
    _curve.dispose();
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final waiting = _waiting;
    final offset = Tween(
      begin: Offset(widget.slideFrom * 0.06, 0),
      end: Offset.zero,
    ).animate(_curve);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        // Escondido e sem toques enquanto o indicador está visível.
        IgnorePointer(
          ignoring: waiting,
          child: ExcludeSemantics(
            excluding: waiting,
            child: FadeTransition(
              opacity: _curve,
              child: SlideTransition(position: offset, child: widget.child),
            ),
          ),
        ),
        if (waiting)
          const Positioned.fill(
            child: IgnorePointer(child: Center(child: AppSpinner())),
          ),
      ],
    );
  }
}
