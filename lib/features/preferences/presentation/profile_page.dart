import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/formatters.dart';
import '../../../core/network/mock_scenario.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_theme.dart';
import '../../../core/widgets/kit.dart';
import '../../transactions/presentation/sync/sync_cubit.dart';
import '../domain/preferences.dart';
import 'preferences_cubit.dart';
import 'privacy.dart';
import '../../../l10n/l10n.dart';

/// Privacidade, aparência, dados e, no ambiente dev, o cenário simulado.
class ProfilePage extends StatefulWidget {
  const ProfilePage({
    required this.formatters,
    required this.onOpenTutorial,
    required this.onOpenBudgets,
    this.mock,
    super.key,
  });

  final Formatters formatters;
  final VoidCallback onOpenTutorial;
  final VoidCallback onOpenBudgets;

  /// `null` fora do ambiente dev.
  final MockController? mock;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final themes = {
      AppThemeMode.system: l10n.themeSystem,
      AppThemeMode.light: l10n.themeLight,
      AppThemeMode.dark: l10n.themeDark,
    };
    final scenarios = {
      MockScenario.normal: l10n.scenarioNormal,
      MockScenario.slow: l10n.scenarioSlow,
      MockScenario.rateLimited: l10n.scenarioRateLimited,
      MockScenario.serverError: l10n.scenarioServerError,
      MockScenario.malformed: l10n.scenarioMalformed,
      MockScenario.offline: l10n.scenarioOffline,
    };
    final preferences = context.watch<PreferencesCubit>();
    final mock = widget.mock;
    return Scaffold(
      body: Column(
        children: [
          PageHeader(title: l10n.profileAndSettings),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                _section(l10n.sectionPrivacy),
                _Row(
                  icon: AppIcons.hide,
                  title: l10n.hideValues,
                  subtitle: l10n.hideValuesEverywhere,
                  toggled: preferences.state.hideBalance,
                  trailing: AppSwitch(value: preferences.state.hideBalance),
                  onTap: () async {
                    final result = await preferences.toggleBalance();
                    if (context.mounted) reportAuth(context, result);
                  },
                ),
                _Row(
                  icon: AppIcons.lock,
                  title: l10n.biometricLock,
                  subtitle: l10n.biometricLockHint,
                  toggled: preferences.state.biometricLock,
                  trailing: AppSwitch(value: preferences.state.biometricLock),
                  onTap: () async {
                    final result = await preferences.setBiometricLock(
                      enabled: !preferences.state.biometricLock,
                    );
                    if (context.mounted) reportAuth(context, result);
                  },
                ),
                _section(l10n.sectionPlanning),
                _Row(
                  icon: AppIcons.budget,
                  title: l10n.monthBudgets,
                  subtitle: l10n.budgetsHint,
                  trailing: Icon(
                    AppIcons.next,
                    size: 18,
                    color: context.colors.muted,
                  ),
                  onTap: widget.onOpenBudgets,
                ),
                _section(l10n.sectionAppearance),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final entry in themes.entries)
                      AppChip(
                        label: entry.value,
                        selected: preferences.state.theme == entry.key,
                        onTap: () => preferences.setTheme(entry.key),
                      ),
                  ],
                ),
                _section(l10n.sectionData),
                BlocBuilder<SyncCubit, SyncState>(
                  builder: (context, sync) {
                    final meta = sync.meta;
                    return _Row(
                      icon: AppIcons.refresh,
                      title: sync.isSyncing ? l10n.syncing : l10n.syncNow,
                      subtitle: meta == null
                          ? l10n.neverSynced
                          : l10n.lastSynced(
                              widget.formatters.dateTime(meta.syncedAt),
                            ),
                      onTap: context.read<SyncCubit>().refresh,
                    );
                  },
                ),
                _Row(
                  icon: AppIcons.tutorial,
                  title: l10n.reviewTutorial,
                  subtitle: l10n.tutorialHint,
                  trailing: Icon(
                    AppIcons.next,
                    size: 18,
                    color: context.colors.muted,
                  ),
                  onTap: widget.onOpenTutorial,
                ),
                if (mock != null) ...[
                  _section(l10n.sectionScenario),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final entry in scenarios.entries)
                        AppChip(
                          label: entry.value,
                          selected: mock.scenario == entry.key,
                          onTap: () {
                            setState(() => mock.scenario = entry.key);
                            context.read<SyncCubit>().refresh();
                          },
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String text) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 8),
    child: SectionTitle(text),
  );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
    this.toggled,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool? toggled;

  @override
  Widget build(BuildContext context) => Semantics(
    toggled: toggled,
    child: Pressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            IconTile(icon: icon),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.texts.bodyLarge),
                  Text(
                    subtitle,
                    style: context.texts.bodySmall?.copyWith(
                      color: context.colors.muted,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 12), trailing!],
          ],
        ),
      ),
    ),
  );
}
