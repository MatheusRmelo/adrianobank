import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/mock_scenario.dart';
import '../domain/preferences.dart';
import 'preferences_cubit.dart';

/// Tema e, no ambiente dev, o cenário simulado da API.
class SettingsSheet extends StatefulWidget {
  const SettingsSheet({this.mock, this.onScenarioChanged, super.key});

  /// `null` fora do ambiente dev.
  final MockController? mock;
  final VoidCallback? onScenarioChanged;

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<SettingsSheet> {
  static const _themes = {
    AppThemeMode.system: 'Tema do sistema',
    AppThemeMode.light: 'Claro',
    AppThemeMode.dark: 'Escuro',
  };

  static const _scenarios = {
    MockScenario.normal: 'Normal',
    MockScenario.slow: 'Rede lenta',
    MockScenario.rateLimited: 'Limite (429)',
    MockScenario.serverError: 'Erro 500',
    MockScenario.malformed: 'Resposta inválida',
    MockScenario.offline: 'Offline',
  };

  @override
  Widget build(BuildContext context) {
    final mock = widget.mock;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Aparência'),
          const SizedBox(height: 8),
          BlocBuilder<PreferencesCubit, Preferences>(
            builder: (context, preferences) => Wrap(
              spacing: 8,
              children: [
                for (final entry in _themes.entries)
                  ChoiceChip(
                    label: Text(entry.value),
                    showCheckmark: false,
                    selected: preferences.theme == entry.key,
                    onSelected: (_) =>
                        context.read<PreferencesCubit>().setTheme(entry.key),
                  ),
              ],
            ),
          ),
          if (mock != null) ...[
            const SizedBox(height: 24),
            const Text('Cenário simulado (dev)'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final entry in _scenarios.entries)
                  ChoiceChip(
                    label: Text(entry.value),
                    showCheckmark: false,
                    selected: mock.scenario == entry.key,
                    onSelected: (_) {
                      setState(() => mock.scenario = entry.key);
                      widget.onScenarioChanged?.call();
                    },
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
