import 'dart:async';

import 'package:adrianobank/app/app.dart';
import 'package:adrianobank/app/dependencies.dart';
import 'package:adrianobank/core/config/env.dart';
import 'package:adrianobank/core/database/app_database.dart';
import 'package:adrianobank/core/network/connectivity.dart';
import 'package:adrianobank/core/network/mock_scenario.dart';
import 'package:adrianobank/core/storage/secure_store.dart';
import 'package:adrianobank/core/time/clock.dart';
import 'package:adrianobank/features/preferences/domain/authenticator.dart';
import 'package:adrianobank/core/widgets/kit.dart';
import 'package:adrianobank/core/widgets/loading.dart';
import 'package:adrianobank/features/preferences/data/shared_preferences_repository.dart';
import 'package:adrianobank/features/transactions/presentation/transaction_tile.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:adrianobank/l10n/l10n.dart';

class _Clock implements Clock {
  @override
  DateTime nowUtc() => DateTime.utc(2026, 11, 30, 15);
}

class _Auth implements Authenticator {
  AuthResult result = AuthResult.success;

  @override
  Future<AuthResult> authenticate(AuthPurpose purpose) async => result;
}

class _Store implements SecureStore {
  final Map<String, String> _values = {};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
}

class _Network implements ConnectivityMonitor {
  bool online = true;
  final StreamController<bool> _changes = StreamController.broadcast();

  void set({required bool online}) {
    this.online = online;
    _changes.add(online);
  }

  @override
  Future<bool> isOnline() async => online;

  @override
  Stream<bool> watch() => _changes.stream;
}

/// App completo, com banco em memória e API simulada. Não usa rede.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<MockController> start(
    WidgetTester tester, {
    _Network? network,
    AppDatabase? existing,
    bool tutorial = false,
    _Auth? auth,
  }) async {
    SharedPreferences.setMockInitialValues({'onboarding_done': !tutorial});
    await initializeDateFormatting('pt_BR');
    final database = existing ?? AppDatabase(NativeDatabase.memory());
    final dependencies = buildDependencies(
      env: const Env(environment: AppEnvironment.dev, apiKey: ''),
      database: database,
      preferences: SharedPreferencesRepository(
        await SharedPreferences.getInstance(),
      ),
      connectivity: network ?? _Network(),
      authenticator: auth ?? _Auth(),
      secureStore: _Store(),
      clock: _Clock(),
    );
    await tester.pumpWidget(
      AdrianoBankApp(
        key: UniqueKey(),
        dependencies: dependencies,
        locale: defaultLocale,
      ),
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      if (existing == null) await database.close();
    });
    return dependencies<MockController>();
  }

  // Espera também o indicador de entrada sumir: antes disso a tela não
  // aceita toques.
  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    bool ready() =>
        finder.evaluate().isNotEmpty &&
        find.byType(AppSpinner).evaluate().isEmpty;
    // Até 30 s: o emulador do CI é bem mais lento que um aparelho.
    for (var i = 0; i < 300 && !ready(); i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(finder, findsWidgets);
    // O conteúdo ainda desliza por 280 ms depois que o indicador some; um
    // toque nesse meio cai fora do alvo em aparelhos lentos.
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  // Sem pumpAndSettle: o indicador de "carregando mais" anima sem parar.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  String textOf(WidgetTester tester, Finder finder) =>
      tester.widget<Text>(finder.first).data!;

  testWidgets('dashboard → extrato → filtro → detalhe → copiar → voltar', (
    tester,
  ) async {
    await start(tester);
    final balance = find.descendant(
      of: find.byKey(const Key('balance')),
      matching: find.byType(Text),
    );
    await waitFor(tester, balance);
    final shown = textOf(tester, balance);
    expect(shown, startsWith('R\$ '));

    await tester.tap(find.byTooltip('Ocultar valores'));
    await settle(tester);
    expect(textOf(tester, balance), '••••••');
    await tester.tap(find.byTooltip('Exibir valores'));
    await settle(tester);
    expect(textOf(tester, balance), shown);

    await tester.tap(find.text('Extrato'));
    await waitFor(tester, find.byKey(const Key('filters')));
    await waitFor(tester, find.byType(TransactionTile));

    await tester.tap(find.byKey(const Key('filters')));
    await settle(tester);
    await tester.tap(find.widgetWithText(AppChip, 'Saída'));
    await tester.pump();
    await tester.ensureVisible(find.text('Aplicar filtros'));
    await settle(tester);
    await tester.tap(find.text('Aplicar filtros'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.enterText(find.byKey(const Key('search')), 'mercado');
    await waitFor(tester, find.textContaining('"mercado"'));
    await waitFor(tester, find.byType(TransactionTile));
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump(const Duration(milliseconds: 500));

    final scrollable = find.descendant(
      of: find.byKey(const PageStorageKey('statement')),
      matching: find.byType(Scrollable),
    );
    double offset() =>
        tester.state<ScrollableState>(scrollable.first).position.pixels;
    await tester.drag(scrollable.first, const Offset(0, -600));
    await tester.pump(const Duration(seconds: 1));
    final before = offset();
    expect(before, greaterThan(0));

    final tile = find.byType(TransactionTile).hitTestable().first;
    final item = tester.widget<TransactionTile>(tile).transaction;
    expect(item.description, contains('Mercado'));
    await tester.tap(tile);
    await waitFor(tester, find.byKey(const Key('copy')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(item.id), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('copy')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('copy')));
    await waitFor(tester, find.text('Identificador copiado'));
    final clipboard = await Clipboard.getData(Clipboard.kTextPlain);
    expect(clipboard?.text, item.id);

    await tester.tap(find.byTooltip('Voltar'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(offset(), before);
    expect(find.textContaining('"mercado"'), findsOneWidget);
  });

  testWidgets('queda do serviço mantém os dados e avisa', (tester) async {
    final mock = await start(tester);
    final balance = find.byKey(const Key('balance'));
    await waitFor(tester, balance);
    mock.scenario = MockScenario.malformed;
    await tester.fling(
      find.byKey(const PageStorageKey('dashboard')),
      const Offset(0, 500),
      1500,
    );
    await waitFor(tester, find.textContaining('desatualizados'));
    expect(balance, findsOneWidget);
  });

  testWidgets('offline: avisa, reabre com cache e se recupera', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final network = _Network();
    final balance = find.byKey(const Key('balance'));
    final warning = find.textContaining('Sem conexão. Os dados são de');

    await start(tester, network: network, existing: database);
    await waitFor(tester, balance);
    expect(warning, findsNothing);

    network.set(online: false);
    await waitFor(tester, warning);

    // App fechado e reaberto, ainda sem rede.
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
    await start(tester, network: network, existing: database);
    await waitFor(tester, balance);
    await waitFor(tester, warning);

    network.set(online: true);
    for (var i = 0; i < 50 && warning.evaluate().isNotEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(warning, findsNothing);
  });

  testWidgets('offline sem cache oferece nova tentativa', (tester) async {
    final network = _Network()..online = false;
    await start(tester, network: network);
    await waitFor(tester, find.text('Você está sem conexão'));
    network.online = true;
    await tester.tap(find.text('Tentar novamente'));
    await waitFor(tester, find.byKey(const Key('balance')));
  });

  testWidgets('tutorial aparece uma vez, aplica a escolha e pode ser revisto', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await start(tester, existing: database, tutorial: true);
    for (var i = 0; i < 3; i++) {
      await waitFor(tester, find.text('Continuar'));
      await tester.tap(find.text('Continuar'));
      await settle(tester);
    }
    await tester.tap(find.text('Começar com valores ocultos'));
    await waitFor(tester, find.byTooltip('Exibir valores'));

    await settle(tester);

    final store = await SharedPreferences.getInstance();
    expect(store.getBool('onboarding_done'), isTrue);

    await tester.tap(find.byTooltip('Perfil e ajustes'));
    await waitFor(tester, find.text('Rever o tutorial'));
    await settle(tester);
    await tester.tap(find.text('Rever o tutorial'));
    await waitFor(tester, find.text('Pular'));
    await settle(tester);
    await tester.tap(find.text('Pular'));
    await settle(tester);
    expect(find.text('Rever o tutorial'), findsOneWidget);
  });

  testWidgets('atalho de categoria abre o extrato filtrado', (tester) async {
    await start(tester);
    final category = find.text('Alimentação');
    await waitFor(tester, find.byKey(const Key('balance')));
    await tester.dragUntilVisible(
      category,
      find.byKey(const PageStorageKey('dashboard')),
      const Offset(0, -150),
    );
    await settle(tester);
    await tester.tap(category.first);
    await waitFor(tester, find.byType(TransactionTile));
    await settle(tester);
    expect(find.textContaining('Alimentação ·'), findsWidgets);
  });

  testWidgets('limite criado no perfil vira aviso no início', (tester) async {
    await start(tester);
    await waitFor(tester, find.byKey(const Key('balance')));
    await tester.tap(find.byTooltip('Perfil e ajustes'));
    await waitFor(tester, find.text('Limites do mês'));
    await settle(tester);
    await tester.tap(find.text('Limites do mês'));
    await waitFor(tester, find.text('Alimentação'));
    await settle(tester);
    await tester.tap(find.text('Alimentação'));
    await waitFor(tester, find.byKey(const Key('limit')));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('limit')), '100');
    await tester.pump();
    await tester.tap(find.text('Salvar limite'));
    await waitFor(tester, find.textContaining('do limite'));
    for (var i = 0; i < 2; i++) {
      await settle(tester);
      await tester.tap(find.byTooltip('Voltar').last);
    }
    await settle(tester);
    final warning = find.textContaining('do limite');
    await tester.dragUntilVisible(
      warning,
      find.byKey(const PageStorageKey('dashboard')),
      const Offset(0, -150),
    );
    expect(warning, findsOneWidget);
  });

  testWidgets('bloqueio: exibir valores exige autenticação', (tester) async {
    final auth = _Auth();
    await start(tester, auth: auth);
    await waitFor(tester, find.byKey(const Key('balance')));
    await tester.tap(find.byTooltip('Perfil e ajustes'));
    await waitFor(tester, find.text('Pedir biometria para exibir'));
    await settle(tester);
    await tester.tap(find.text('Pedir biometria para exibir'));
    await settle(tester);
    await tester.tap(find.text('Ocultar valores'));
    await settle(tester);
    auth.result = AuthResult.denied;
    await tester.tap(find.byTooltip('Voltar'));
    await waitFor(tester, find.byTooltip('Exibir valores'));
    await settle(tester);
    await tester.tap(find.byTooltip('Exibir valores'));
    await settle(tester);
    expect(find.byTooltip('Exibir valores'), findsOneWidget);
    auth.result = AuthResult.success;
    await tester.tap(find.byTooltip('Exibir valores'));
    await waitFor(tester, find.byTooltip('Ocultar valores'));
  });
}
