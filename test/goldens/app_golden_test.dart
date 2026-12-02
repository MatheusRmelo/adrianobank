@Tags(['golden'])
library;

import 'package:adrianobank/app/app.dart';
import 'package:adrianobank/app/dependencies.dart';
import 'package:adrianobank/core/config/env.dart';
import 'package:adrianobank/core/database/app_database.dart';
import 'package:adrianobank/features/preferences/domain/preferences.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_http.dart';
import '../helpers/fakes.dart';
import '../helpers/mocks.dart';

import 'package:adrianobank/l10n/l10n.dart';

/// App completo com dados determinísticos, relógio e fuso fixos.
/// Atualizar: flutter test --tags golden --update-goldens (no Windows).
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeDateFormatting('pt_BR');
    final manifest = await rootBundle.loadString('FontManifest.json');
    final families = RegExp(r'"family":"([^"]+)"[^\]]*?"asset":"([^"]+)"');
    for (final match in families.allMatches(manifest)) {
      final family = match[1]!;
      if (family == 'Jakarta' || family.contains('Lucide')) {
        await (FontLoader(family)..addFont(rootBundle.load(match[2]!))).load();
      }
    }
  });

  for (final theme in [AppThemeMode.light, AppThemeMode.dark]) {
    group(theme.name, () {
      late AppDatabase database;

      Future<void> settle(WidgetTester tester) async {
        for (var i = 0; i < 12; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 40)),
          );
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      Future<void> start(WidgetTester tester, {bool tutorial = false}) async {
        tester.view
          ..physicalSize = const Size(780, 1688)
          ..devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        database = AppDatabase(NativeDatabase.memory());
        final dependencies = buildDependencies(
          env: const Env(environment: AppEnvironment.dev, apiKey: ''),
          database: database,
          preferences: MemoryPreferences(
            Preferences(theme: theme, onboardingDone: !tutorial),
          ),
          authenticator: FakeAuthenticator(),
          secureStore: MemorySecureStore(const {
            'category_limits':
                '{"food":150000,"transport":90000,"leisure":20000}',
          }),
          sharer: FakeSharer(),
          connectivity: FakeConnectivity(),
          clock: FakeClock(),
          zone: const FakeZone(),
        );
        await tester.pumpWidget(
          AdrianoBankApp(dependencies: dependencies, locale: defaultLocale),
        );
        await settle(tester);
      }

      Future<void> tap(WidgetTester tester, Finder finder) async {
        await tester.tap(finder);
        await settle(tester);
      }

      void golden(
        String name,
        Future<void> Function(WidgetTester tester) open, {
        bool tutorial = false,
      }) => testWidgets(name, (tester) async {
        await start(tester, tutorial: tutorial);
        await open(tester);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('images/${theme.name}_$name.png'),
        );
        await tester.pumpWidget(const SizedBox());
        await settle(tester);
        await tester.runAsync(database.close);
      });

      golden('tutorial', (tester) async {}, tutorial: true);
      golden('inicio', (tester) async {});
      golden('inicio_oculto', (tester) async {
        await tap(tester, find.byTooltip('Ocultar valores'));
      });
      golden('inicio_rolado', (tester) async {
        await tester.drag(
          find.byKey(const PageStorageKey('dashboard')),
          const Offset(0, -560),
        );
        await settle(tester);
      });
      golden('extrato', (tester) => tap(tester, find.text('Extrato')));
      golden('filtros', (tester) async {
        await tap(tester, find.text('Extrato'));
        await tap(tester, find.byKey(const Key('filters')));
      });
      golden('calendario', (tester) async {
        await tap(tester, find.text('Extrato'));
        await tap(tester, find.byKey(const Key('filters')));
        await tap(tester, find.text('Escolher datas'));
      });
      golden('comprovante', (tester) async {
        await tap(tester, find.text('Extrato'));
        await tap(tester, find.text('Padaria Trigo Dourado').first);
      });
      golden('cripto', (tester) => tap(tester, find.text('Cripto')));
      golden('ativo', (tester) async {
        await tap(tester, find.text('Cripto'));
        await tap(tester, find.text('Bitcoin'));
      });
      golden(
        'perfil',
        (tester) => tap(tester, find.byTooltip('Perfil e ajustes')),
      );
      golden('limites', (tester) async {
        await tap(tester, find.byTooltip('Perfil e ajustes'));
        await tap(tester, find.text('Limites do mês'));
      });
    });
  }
}
