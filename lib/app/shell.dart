import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/widgets/app_icons.dart';
import '../core/widgets/app_theme.dart';
import '../core/widgets/kit.dart';
import '../core/widgets/loading.dart';
import '../l10n/l10n.dart';

/// Abas principais. Voltar do sistema leva ao início antes de sair do app.
class AppShell extends StatelessWidget {
  const AppShell(this.shell, {super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: shell.currentIndex == 0,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) shell.goBranch(0);
    },
    child: Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.background,
          border: Border(top: BorderSide(color: context.colors.border)),
        ),
        child: SafeArea(
          top: false,
          child: _TabBar(
            tabs: [
              (AppIcons.home, context.l10n.tabHome),
              (AppIcons.statement, context.l10n.tabStatement),
              (AppIcons.crypto, context.l10n.tabCrypto),
            ],
            selected: shell.currentIndex,
            onSelect: shell.goBranch,
          ),
        ),
      ),
    ),
  );
}

/// Abas mantidas vivas (filtros e rolagem), com entrada animada: indicador de
/// carregamento e depois o conteúdo deslizando do lado de onde veio.
class ShellBranches extends StatefulWidget {
  const ShellBranches({required this.index, required this.children, super.key});

  final int index;
  final List<Widget> children;

  @override
  State<ShellBranches> createState() => _ShellBranchesState();
}

class _ShellBranchesState extends State<ShellBranches> {
  late final List<int> _entries = List.filled(widget.children.length, 0);
  double _from = 0;

  @override
  void didUpdateWidget(ShellBranches old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) {
      _from = (widget.index - old.index).sign.toDouble();
      _entries[widget.index]++;
    }
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      for (final (index, child) in widget.children.indexed)
        Offstage(
          offstage: index != widget.index,
          child: TickerMode(
            enabled: index == widget.index,
            child: LoadingGate(
              entry: _entries[index],
              slideFrom: _from,
              child: child,
            ),
          ),
        ),
    ],
  );
}

class _TabBar extends StatelessWidget {
  const _TabBar({
    required this.tabs,
    required this.selected,
    required this.onSelect,
  });

  final List<(IconData, String)> tabs;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Stack(
      children: [
        Row(
          children: [
            for (final (index, (icon, label)) in tabs.indexed)
              Expanded(
                child: _Tab(
                  icon: icon,
                  label: label,
                  selected: selected == index,
                  onTap: () => onSelect(index),
                ),
              ),
          ],
        ),
        // Um único indicador que desliza até a aba escolhida.
        Positioned.fill(
          bottom: null,
          child: AnimatedAlign(
            duration: reduce
                ? Duration.zero
                : const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            alignment: Alignment(
              tabs.length == 1 ? 0 : -1 + 2 * selected / (tabs.length - 1),
              -1,
            ),
            child: FractionallySizedBox(
              widthFactor: 1 / tabs.length,
              child: Center(
                child: Container(
                  key: const Key('tab-indicator'),
                  width: 32,
                  height: 3,
                  decoration: BoxDecoration(
                    color: context.colors.accent,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(3),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = selected ? colors.text : colors.muted;
    return Pressable(
      onTap: onTap,
      selected: selected,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          AnimatedScale(
            scale: selected ? 1.1 : 1,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutBack,
            child: Icon(icon, size: 22, color: ink),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textScaler: MediaQuery.textScalerOf(context)
                .clamp(maxScaleFactor: 1.5),
            style: context.texts.labelSmall?.copyWith(color: ink),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
