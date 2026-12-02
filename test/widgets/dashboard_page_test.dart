import 'package:adrianobank/core/error/failure.dart';
import 'package:adrianobank/core/time/calendar_date.dart';
import 'package:adrianobank/features/budgets/domain/budget.dart';
import 'package:adrianobank/features/budgets/presentation/budget_cubit.dart';
import 'package:adrianobank/features/preferences/domain/authenticator.dart';
import 'package:adrianobank/features/transactions/domain/spending_comparison.dart';
import 'package:adrianobank/core/money/money.dart';
import 'package:adrianobank/core/time/period.dart';
import 'package:adrianobank/features/dashboard/domain/get_dashboard.dart';
import 'package:adrianobank/features/dashboard/presentation/dashboard_bloc.dart';
import 'package:adrianobank/features/dashboard/presentation/dashboard_page.dart';
import 'package:adrianobank/features/preferences/domain/preferences.dart';
import 'package:adrianobank/features/transactions/domain/ledger.dart';
import 'package:adrianobank/features/transactions/domain/ledger_calculator.dart';
import 'package:adrianobank/features/transactions/domain/transaction.dart';
import 'package:adrianobank/features/transactions/domain/transaction_filter.dart';
import 'package:adrianobank/features/transactions/presentation/sync/sync_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/fakes.dart';
import '../helpers/mocks.dart';
import 'pump.dart';

import 'package:adrianobank/l10n/l10n.dart';

class _Bloc extends MockBloc<DashboardRequested, DashboardState>
    implements DashboardBloc {}

class _Budgets extends MockCubit<BudgetState> implements BudgetCubit {}

void main() {
  setUpAll(() => registerFallbackValue(const DashboardRequested()));

  Dashboard data({
    List<Transaction>? recent,
    LedgerMeta? meta,
    SpendingComparison? comparison,
  }) {
    final items = recent ?? [tx(cents: 123456)];
    return Dashboard(
      balance: const Balance(available: Money(500050), reserved: Money(1000)),
      summary: const LedgerCalculator(zone)
          .summarize(const LastDays(7).resolve(periods.today), items),
      recent: items,
      comparison: comparison,
      meta: meta ?? testMeta,
    );
  }

  Future<_Bloc> pump(
    WidgetTester tester,
    DashboardState state, {
    SyncState? sync,
    Preferences preferences = const Preferences(),
    bool dark = false,
    double textScale = 1,
    void Function(Transaction)? onOpen,
    void Function(TransactionFilter)? onStatement,
    VoidCallback? onBudgets,
    List<BudgetStatus> budgets = const [],
    FakeAuthenticator? authenticator,
    Locale locale = defaultLocale,
  }) async {
    final bloc = _Bloc();
    when(() => bloc.state).thenReturn(state);
    final budget = _Budgets();
    when(() => budget.state).thenReturn(BudgetState(items: budgets));
    await pumpPage(
      tester,
      DashboardPage(
        formatters: formatters.forLanguage(locale.languageCode),
        periods: periods,
        onOpenTransaction: onOpen ?? (_) {},
        onOpenStatement: onStatement ?? (_) {},
        onOpenCrypto: () {},
        onOpenProfile: () {},
        onOpenBudgets: onBudgets ?? () {},
      ),
      sync: syncWith(sync ?? SyncState(meta: testMeta)),
      authenticator: authenticator,
      blocs: [
        BlocProvider<DashboardBloc>.value(value: bloc),
        BlocProvider<BudgetCubit>.value(value: budget),
      ],
      preferences: preferences,
      dark: dark,
      textScale: textScale,
      locale: locale,
    );
    return bloc;
  }

  testWidgets('carregando', (tester) async {
    await pump(
      tester,
      const DashboardState(),
      sync: const SyncState(isSyncing: true),
    );
    expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
  });

  testWidgets('erro com nova tentativa', (tester) async {
    final bloc = await pump(
      tester,
      const DashboardState(),
      sync: const SyncState(failure: ServerFailure()),
    );
    await tester.tap(find.text('Tentar novamente'));
    verify(() => bloc.add(const DashboardRequested())).called(1);
  });

  testWidgets('sem conexão e sem cache', (tester) async {
    await pump(
      tester,
      const DashboardState(),
      sync: const SyncState(isOnline: false, failure: NetworkFailure()),
    );
    expect(find.text('Você está sem conexão'), findsOneWidget);
  });

  testWidgets('vazio', (tester) async {
    usePhone(tester);
    await pump(tester, DashboardState(data: data(recent: const [])));
    await tester.scrollUntilVisible(
      find.text('Nenhuma transação ainda'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Nenhuma transação ainda'), findsOneWidget);
  });

  testWidgets('mostra saldo, reserva e totais', (tester) async {
    await pump(tester, DashboardState(data: data()));
    expect(find.text('R\$ 5.000,50'), findsOneWidget);
    expect(find.textContaining('R\$ 10,00 já reservados'), findsOneWidget);
    // Total de saídas, categoria e a própria transação coincidem.
    expect(find.text('R\$ 1.234,56'), findsWidgets);
  });

  testWidgets('em inglês: textos e formato de dinheiro', (tester) async {
    await pump(
      tester,
      DashboardState(data: data()),
      locale: const Locale('en'),
    );
    expect(find.text('Available balance'), findsOneWidget);
    expect(find.text('R\$ 5,000.50'), findsOneWidget);
    expect(find.textContaining('R\$ 10.00 already reserved'), findsOneWidget);
    expect(find.text('Saldo disponível'), findsNothing);
  });

  testWidgets('ocultar esconde valores, inclusive do leitor de tela', (
    tester,
  ) async {
    await pump(tester, DashboardState(data: data()));
    await tester.tap(find.byTooltip('Ocultar valores'));
    await tester.pump();
    expect(find.textContaining('R\$'), findsNothing);
    expect(find.bySemanticsLabel(RegExp(r'5\.000|1\.234')), findsNothing);
    expect(find.bySemanticsLabel('Valor oculto'), findsWidgets);
    expect(find.byTooltip('Exibir valores'), findsOneWidget);
  });

  testWidgets('inicia oculto se a preferência estiver salva', (tester) async {
    await pump(
      tester,
      DashboardState(data: data()),
      preferences: const Preferences(hideBalance: true),
    );
    expect(find.textContaining('R\$'), findsNothing);
  });

  testWidgets('offline com cache avisa que pode estar desatualizado', (
    tester,
  ) async {
    await pump(
      tester,
      DashboardState(data: data()),
      sync: SyncState(isOnline: false, meta: testMeta),
    );
    expect(find.textContaining('30/11/2026 às 12:00'), findsOneWidget);
    expect(find.textContaining('desatualizados'), findsOneWidget);
    expect(find.text('R\$ 5.000,50'), findsOneWidget);
  });

  testWidgets('avisa quando a sincronização foi incompleta', (tester) async {
    final meta = LedgerMeta(
      openingBalance: Money.zero,
      syncedAt: testMeta.syncedAt,
      inconsistentItems: 2,
    );
    await pump(
      tester,
      DashboardState(data: data(meta: meta)),
      sync: SyncState(meta: meta),
    );
    expect(find.textContaining('incompletos'), findsOneWidget);
  });

  testWidgets('troca o período', (tester) async {
    final bloc = await pump(tester, DashboardState(data: data()));
    await tester.tap(find.text('30 dias'));
    verify(() => bloc.add(const DashboardRequested(LastDays(30)))).called(1);
  });

  testWidgets('abre a transação tocada', (tester) async {
    Transaction? opened;
    await pump(
      tester,
      DashboardState(data: data()),
      onOpen: (item) => opened = item,
    );
    await tester.scrollUntilVisible(
      find.text('Padaria'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Padaria'));
    await tester.pump();
    await tester.tap(find.text('Padaria'));
    expect(opened?.id, 'tx-1');
  });

  group('atalhos abrem o extrato filtrado:', () {
    for (final (label, filter) in const [
      (
        'R\$ 10,00 já reservados',
        TransactionFilter(
          types: {TransactionType.debit},
          statuses: {TransactionStatus.pending},
        ),
      ),
      ('Recebidos', TransactionFilter(types: {TransactionType.credit})),
      ('Enviados', TransactionFilter(types: {TransactionType.debit})),
      ('Pendentes', TransactionFilter(statuses: {TransactionStatus.pending})),
      (
        'Alimentação',
        TransactionFilter(
          types: {TransactionType.debit},
          statuses: {TransactionStatus.completed},
          categories: {TransactionCategory.food},
          period: LastDays(7),
        ),
      ),
      ('Ver todas', TransactionFilter()),
    ]) {
      testWidgets(label, (tester) async {
        TransactionFilter? opened;
        await pump(
          tester,
          DashboardState(data: data()),
          onStatement: (value) => opened = value,
        );
        await tester.scrollUntilVisible(
          find.text(label),
          100,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(find.text(label));
        await tester.pump();
        await tester.tap(find.text(label));
        expect(opened, filter);
      });
    }
  });

  group('comparação', () {
    for (final (current, previous, period, text) in const [
      (88, 100, LastDays(7), 'Você gastou 12% menos que nos 7 dias anteriores'),
      (
        150,
        100,
        CurrentMonth(),
        'Você gastou 50% mais que no mesmo período do mês passado',
      ),
      (
        100,
        100,
        CustomPeriod(CalendarDate(2026, 1, 1), CalendarDate(2026, 1, 2)),
        'Você gastou o mesmo que no período anterior',
      ),
      (
        9999,
        1,
        LastDays(7),
        'Você gastou mais de 999% mais que nos 7 dias anteriores',
      ),
    ]) {
      testWidgets(text, (tester) async {
        await pump(
          tester,
          DashboardState(
            period: period,
            data: data(
              comparison: SpendingComparison(
                current: Money(current),
                previous: Money(previous),
              ),
            ),
          ),
        );
        expect(find.text(text), findsOneWidget);
      });
    }

    testWidgets('some sem base ou com valores ocultos', (tester) async {
      await pump(tester, DashboardState(data: data()));
      expect(find.textContaining('Você gastou'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await pump(
        tester,
        DashboardState(
          data: data(
            comparison: const SpendingComparison(
              current: Money(1),
              previous: Money(2),
            ),
          ),
        ),
        preferences: const Preferences(hideBalance: true),
      );
      expect(find.textContaining('Você gastou'), findsNothing);
    });
  });

  group('limites', () {
    BudgetStatus status(int spent) => BudgetStatus(
      category: TransactionCategory.food,
      limit: const Money(1000),
      spent: Money(spent),
    );
    for (final (budgets, text) in [
      (<BudgetStatus>[], 'Crie limites de gasto'),
      ([status(100)], 'Tudo dentro do planejado'),
      ([status(850)], '85% usado, restam R\$ 1,50'),
      ([status(1000)], 'Chegou ao limite'),
      ([status(1250)], 'Passou R\$ 2,50 do limite'),
    ]) {
      testWidgets(text, (tester) async {
        var opened = 0;
        await pump(
          tester,
          DashboardState(data: data()),
          budgets: budgets,
          onBudgets: () => opened++,
        );
        await tester.scrollUntilVisible(
          find.text(text),
          100,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(find.text(text));
        await tester.pump();
        await tester.tap(find.text(text));
        expect(opened, 1);
      });
    }

    testWidgets('com valores ocultos o aviso não revela dinheiro', (
      tester,
    ) async {
      await pump(
        tester,
        DashboardState(data: data()),
        budgets: [status(1250)],
        preferences: const Preferences(hideBalance: true),
      );
      await tester.scrollUntilVisible(
        find.text('Passou do limite'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('R\$'), findsNothing);
    });
  });

  testWidgets('bloqueio: negado avisa e mantém oculto; aceito exibe', (
    tester,
  ) async {
    final auth = FakeAuthenticator()..result = AuthResult.denied;
    await pump(
      tester,
      DashboardState(data: data()),
      preferences: const Preferences(biometricLock: true),
      authenticator: auth,
    );
    expect(find.textContaining('R\$'), findsNothing);
    await tester.tap(find.byTooltip('Exibir valores'));
    await tester.pump();
    expect(find.text('Não foi possível confirmar que é você'), findsOneWidget);
    expect(find.textContaining('R\$'), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 3));

    auth.result = AuthResult.success;
    await tester.tap(find.byTooltip('Exibir valores'));
    await tester.pump();
    expect(find.text('R\$ 5.000,50'), findsOneWidget);
  });

  testWidgets('sem gastos não mostra o cartão de categorias', (tester) async {
    await pump(tester, DashboardState(data: data(recent: const [])));
    expect(find.text('Para onde foi seu dinheiro'), findsNothing);
  });

  testWidgets('tocar no gráfico mostra os valores do dia', (tester) async {
    await pump(tester, DashboardState(data: data()));
    final chart = find.bySemanticsLabel(RegExp('Gráfico de evolução'));
    await tester.ensureVisible(chart);
    await tester.pump();
    final box = tester.getRect(chart);
    await tester.tapAt(Offset(box.right - 4, box.center.dy));
    await tester.pump();
    expect(find.textContaining('30/11 · '), findsOneWidget);
  });

  for (final dark in [false, true]) {
    testWidgets('acessibilidade no tema ${dark ? 'escuro' : 'claro'}', (
      tester,
    ) async {
      usePhone(tester);
      final handle = tester.ensureSemantics();
      await pump(tester, DashboardState(data: data()), dark: dark);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  }

  testWidgets('fonte a 200% não estoura o layout', (tester) async {
    usePhone(tester);
    await pump(tester, DashboardState(data: data()), textScale: 2);
    await tester.scrollUntilVisible(
      find.text('Padaria'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });
}
