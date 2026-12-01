import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/widgets/app_icons.dart';
import '../core/widgets/app_theme.dart';
import '../core/widgets/kit.dart';

/// Abas principais. Voltar do sistema leva ao início antes de sair do app.
class AppShell extends StatelessWidget {
  const AppShell(this.shell, {super.key});

  final StatefulNavigationShell shell;

  static const _tabs = [
    (AppIcons.home, 'Início'),
    (AppIcons.statement, 'Extrato'),
    (AppIcons.crypto, 'Cripto'),
  ];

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
          child: Row(
            children: [
              for (final (index, (icon, label)) in _tabs.indexed)
                Expanded(
                  child: _Tab(
                    icon: icon,
                    label: label,
                    selected: shell.currentIndex == index,
                    onTap: () => shell.goBranch(index),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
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
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: selected ? 28 : 0,
            height: 3,
            decoration: BoxDecoration(
              color: colors.accent,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 9),
          Icon(icon, size: 22, color: ink),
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
