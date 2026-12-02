import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_icons.dart';
import 'app_theme.dart';
import '../../l10n/l10n.dart';

/// Base de tudo que é tocável: encolhe de leve ao pressionar, sem ondulação.
class Pressable extends StatefulWidget {
  const Pressable({
    required this.child,
    required this.onTap,
    this.radius = AppTheme.radius,
    this.label,
    this.selected,
    this.isButton = true,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double radius;
  final String? label;
  final bool? selected;
  final bool isButton;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: widget.isButton,
      label: widget.label,
      selected: widget.selected,
      child: AnimatedScale(
        scale: _down && !MediaQuery.disableAnimationsOf(context) ? 0.97 : 1,
        duration: const Duration(milliseconds: 110),
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (down) => setState(() => _down = down),
          borderRadius: BorderRadius.circular(widget.radius),
          focusColor: context.colors.accent.withValues(alpha: 0.25),
          child: widget.child,
        ),
      ),
    ),
  );
}

class RoundButton extends StatelessWidget {
  const RoundButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.foreground,
    this.background,
    this.badge = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? foreground;
  final Color? background;
  final bool badge;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    radius: 24,
    child: Tooltip(
      message: label,
      child: SizedBox.square(
        dimension: 48,
        child: Center(
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: background ?? context.colors.surface,
              shape: BoxShape.circle,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, size: 20, color: foreground ?? context.colors.text),
                if (badge)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: context.colors.accent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: context.colors.surface,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

enum ButtonTone { brand, accent, quiet, outline }

class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onTap,
    this.icon,
    this.tone = ButtonTone.brand,
    this.expand = true,
    super.key,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final ButtonTone tone;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final icon = this.icon;
    final (fill, ink) = switch (tone) {
      ButtonTone.brand => (colors.brand, colors.onBrand),
      ButtonTone.accent => (colors.accent, colors.onAccent),
      ButtonTone.quiet => (colors.surface, colors.text),
      ButtonTone.outline => (colors.background, colors.text),
    };
    return Pressable(
      onTap: onTap,
      radius: 28,
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        width: expand ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        decoration: BoxDecoration(
          color: fill,
          border: tone == ButtonTone.outline
              ? Border.all(color: colors.border)
              : null,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: ink),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: context.texts.labelLarge?.copyWith(color: ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LinkButton extends StatelessWidget {
  const LinkButton({
    required this.label,
    required this.onTap,
    this.color,
    super.key,
  });

  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    radius: 12,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
      child: Align(
        widthFactor: 1,
        heightFactor: 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            label,
            style: context.texts.labelMedium?.copyWith(
              color: color ?? context.colors.brand,
            ),
          ),
        ),
      ),
    ),
  );
}

class AppChip extends StatelessWidget {
  const AppChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = selected ? colors.onBrand : colors.text;
    final icon = this.icon;
    return Pressable(
      onTap: onTap,
      radius: 22,
      selected: selected,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Container(
          constraints: const BoxConstraints(minHeight: 42, minWidth: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? colors.brand : colors.surface,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: ink),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  style: context.texts.labelMedium?.copyWith(color: ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Chips em uma linha que rola na horizontal, de borda a borda.
class ChipRow extends StatelessWidget {
  const ChipRow({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: AppTheme.gutter),
    child: Row(spacing: 8, children: children),
  );
}

class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.padding = const EdgeInsets.all(20),
    super.key,
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: context.colors.background,
      borderRadius: BorderRadius.circular(AppTheme.radius),
      border: Border.all(color: context.colors.border),
    ),
    child: child,
  );
}

/// Ícone em um quadrado de cantos macios.
class IconTile extends StatelessWidget {
  const IconTile({
    required this.icon,
    this.foreground,
    this.background,
    this.size = 46,
    super.key,
  });

  final IconData icon;
  final Color? foreground;
  final Color? background;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: background ?? context.colors.surface,
      borderRadius: BorderRadius.circular(size * 0.34),
    ),
    child: Icon(
      icon,
      size: size * 0.44,
      color: foreground ?? context.colors.text,
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(text, style: context.texts.titleMedium),
  );
}

/// Cabeçalho das telas internas.
class PageHeader extends StatelessWidget {
  const PageHeader({this.title, this.large = false, this.trailing, super.key});

  final String? title;

  /// Telas de aba: título grande, sem voltar.
  final bool large;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(large ? 20 : 12, 12, 12, 8),
        child: Row(
          children: [
            if (!large) ...[
              RoundButton(
                icon: AppIcons.back,
                label: context.l10n.back,
                onTap: () => Navigator.maybePop(context),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: title == null
                  ? const SizedBox.shrink()
                  : Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: large
                            ? context.texts.headlineMedium
                            : context.texts.titleMedium,
                      ),
                    ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// Marca: dois degraus formando um "A".
class BrandMark extends StatelessWidget {
  const BrandMark({this.size = 32, this.color, super.key});

  final double size;

  /// Cor das barras menores; o padrão serve ao fundo de destaque.
  final Color? color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _MarkPainter(
      context.colors.accent,
      color ?? context.colors.onHero,
    ),
  );
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.first, this.second);

  final Color first;
  final Color second;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 10;
    final radius = Radius.circular(unit * 1.1);
    void bar(double x, double top, Color color) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(x * unit, top * unit, (x + 2.2) * unit, 9 * unit),
        radius,
      ),
      Paint()..color = color,
    );
    bar(0.9, 5.6, second);
    bar(3.9, 3.2, second);
    bar(6.9, 0.8, first);
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.first != first || old.second != second;
}

/// Fundo do bloco de destaque, com arcos discretos.
class HeroBackground extends StatelessWidget {
  const HeroBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.colors.hero,
    child: ClipRect(
      child: CustomPaint(
        painter: _ArcsPainter(context.colors.heroDetail),
        child: child,
      ),
    ),
  );
}

class _ArcsPainter extends CustomPainter {
  const _ArcsPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26;
    for (final radius in const [70.0, 140.0, 210.0]) {
      canvas.drawCircle(Offset(size.width + 10, size.height), radius, paint);
    }
  }

  @override
  bool shouldRepaint(_ArcsPainter old) => old.color != color;
}

class AppSwitch extends StatelessWidget {
  const AppSwitch({required this.value, super.key});

  final bool value;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 160),
    width: 50,
    height: 30,
    padding: const EdgeInsets.all(4),
    alignment: value ? Alignment.centerRight : Alignment.centerLeft,
    decoration: BoxDecoration(
      color: value ? context.colors.brand : context.colors.muted,
      borderRadius: BorderRadius.circular(15),
    ),
    child: Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: context.colors.background,
        shape: BoxShape.circle,
      ),
    ),
  );
}

Future<T?> showAppSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.colors.background,
      barrierColor: const Color(0x990B1F20),
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: context.colors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Flexible(child: builder(context)),
          ],
        ),
      ),
    );

/// Aviso curto no topo da tela, longe do polegar e da navegação.
void showToast(
  BuildContext context,
  String message, {
  IconData icon = AppIcons.done,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) =>
        _Toast(message: message, icon: icon, onDone: () => entry.remove()),
  );
  overlay.insert(entry);
}

class _Toast extends StatefulWidget {
  const _Toast({
    required this.message,
    required this.icon,
    required this.onDone,
  });

  final String message;
  final IconData icon;
  final VoidCallback onDone;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final AnimationController _life = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void initState() {
    super.initState();
    _life
      ..addStatusListener((status) {
        if (status.isCompleted) widget.onDone();
      })
      ..forward();
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Positioned(
    top: MediaQuery.paddingOf(context).top + 12,
    left: 20,
    right: 20,
    child: IgnorePointer(
      child: FadeTransition(
        opacity: TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 8),
          TweenSequenceItem(tween: ConstantTween<double>(1), weight: 82),
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 10),
        ]).animate(_life),
        child: Semantics(
          liveRegion: true,
          child: Material(
            color: context.colors.text,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(widget.icon, size: 20, color: context.colors.background),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.message,
                      style: context.texts.labelMedium?.copyWith(
                        color: context.colors.background,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> copyToClipboard(
  BuildContext context,
  String text,
  String message,
) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) showToast(context, message);
}
