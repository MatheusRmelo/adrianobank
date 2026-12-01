import 'package:adrianobank/core/error/failure.dart';
import 'package:adrianobank/core/time/calendar_date.dart';
import 'package:adrianobank/core/time/period.dart';
import 'package:adrianobank/core/widgets/app_icons.dart';
import 'package:adrianobank/core/widgets/calendar_sheet.dart';
import 'package:adrianobank/features/transactions/domain/transaction.dart';
import 'package:adrianobank/features/transactions/domain/transaction_filter.dart';
import 'package:adrianobank/features/transactions/domain/transaction_repository.dart';
import 'package:adrianobank/features/transactions/presentation/statement/statement_bloc.dart';
import 'package:adrianobank/features/transactions/presentation/statement/statement_page.dart';
import 'package:adrianobank/features/transactions/presentation/sync/sync_cubit.dart';
import 'package:adrianobank/features/transactions/presentation/transaction_tile.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/fakes.dart';
import 'pump.dart';

class _Bloc extends MockBloc<StatementEvent, StatementState>
    implements StatementBloc {}

void main() {
  setUpAll(() => registerFallbackValue(const StatementRefreshed()));

  Future<_Bloc> pump(
    WidgetTester tester,
    StatementState state, {
    SyncState? sync,
    double textScale = 1,
    bool dark = false,
  }) async {
    final bloc = _Bloc();
    when(() => bloc.state).thenReturn(state);
    when(() => bloc.isClosed).thenReturn(false);
    await pumpPage(
      tester,
      StatementPage(
        formatters: formatters,
        periods: periods,
        onOpenTransaction: (_) {},
      ),
      sync: sync == null ? null : syncWith(sync),
      blocs: [BlocProvider<StatementBloc>.value(value: bloc)],
      textScale: textScale,
      dark: dark,
    );
    return bloc;
  }

  StatementState ready(
    List<Transaction> items, {
    TransactionFilter filter = const TransactionFilter(),
    PageCursor? next,
    Failure? pageFailure,
  }) => StatementState(
    status: StatementStatus.ready,
    hasLedger: true,
    items: items,
    filter: filter,
    next: next,
    pageFailure: pageFailure,
  );

  testWidgets('carregando', (tester) async {
    await pump(tester, const StatementState(hasLedger: true));
    expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
  });

  testWidgets('primeira sincronização falhou', (tester) async {
    await pump(
      tester,
      const StatementState(status: StatementStatus.ready),
      sync: const SyncState(failure: NetworkFailure()),
    );
    expect(find.text('Você está sem conexão'), findsOneWidget);
  });

  testWidgets('erro com nova tentativa', (tester) async {
    final bloc = await pump(
      tester,
      const StatementState(
        status: StatementStatus.failure,
        failure: CacheFailure(),
      ),
    );
    await tester.tap(find.text('Tentar novamente'));
    verify(() => bloc.add(const StatementRefreshed())).called(1);
  });

  testWidgets('vazio sem dados', (tester) async {
    await pump(tester, ready(const []));
    expect(find.text('Nenhuma transação ainda'), findsOneWidget);
  });

  testWidgets('vazio por filtro permite limpar', (tester) async {
    final bloc = await pump(
      tester,
      ready(const [], filter: const TransactionFilter(query: 'x')),
    );
    expect(find.text('Nenhum resultado'), findsOneWidget);
    await tester.tap(find.text('Limpar filtros'));
    verify(() => bloc.add(const StatementFilterReplaced(TransactionFilter())))
        .called(1);
  });

  testWidgets('agrupa pelo dia local, não pelo dia UTC', (tester) async {
    await pump(
      tester,
      ready([
        tx(id: 'a', at: DateTime.utc(2026, 11, 30, 3)),
        tx(id: 'b', at: DateTime.utc(2026, 11, 30, 2, 59)),
      ]),
    );
    expect(find.text('Hoje'), findsOneWidget);
    expect(find.text('Ontem'), findsOneWidget);
    expect(find.textContaining('00:00'), findsOneWidget);
    expect(find.textContaining('23:59'), findsOneWidget);
  });

  testWidgets('entrada e saída diferem por ícone, sinal e rótulo', (
    tester,
  ) async {
    await pump(
      tester,
      ready([tx(id: 'a', type: TransactionType.credit), tx(id: 'b')]),
    );
    expect(find.text('+ R\$ 10,00'), findsOneWidget);
    expect(find.text('- R\$ 10,00'), findsOneWidget);
    Finder inTile(IconData icon) => find.descendant(
      of: find.byType(TransactionTile),
      matching: find.byIcon(icon),
    );
    expect(inTile(AppIcons.income), findsOneWidget);
    expect(inTile(AppIcons.expense), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Entrada, ')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Saída, ')), findsOneWidget);
  });

  testWidgets('o botão de olho também oculta o extrato', (tester) async {
    await pump(tester, ready([tx()]));
    expect(find.textContaining('R\$'), findsOneWidget);
    await tester.tap(find.byTooltip('Ocultar valores'));
    await tester.pump();
    expect(find.textContaining('R\$'), findsNothing);
  });

  testWidgets('mostra todos os status', (tester) async {
    await pump(
      tester,
      ready([
        for (final status in TransactionStatus.values)
          tx(id: status.name, status: status),
      ]),
    );
    for (final label in [
      'Concluída',
      'Pendente',
      'Falha',
      'Estornada',
      'Em análise',
    ]) {
      expect(find.textContaining('$label ·'), findsOneWidget);
    }
  });

  testWidgets('rolar até o fim pede a próxima página', (tester) async {
    usePhone(tester);
    final bloc = await pump(
      tester,
      ready([
        for (var i = 0; i < 30; i++) tx(id: 't$i'),
      ], next: PageCursor(DateTime.utc(2026), 'x')),
    );
    verifyNever(() => bloc.add(const StatementNextPageRequested()));
    await tester.drag(
      find.byKey(const PageStorageKey('statement')),
      const Offset(0, -3000),
    );
    await tester.pump();
    verify(() => bloc.add(const StatementNextPageRequested()))
        .called(greaterThan(0));
  });

  testWidgets('falha na página: não insiste sozinho, mas permite repetir', (
    tester,
  ) async {
    final bloc = await pump(
      tester,
      ready(
        [tx()],
        next: PageCursor(DateTime.utc(2026), 'x'),
        pageFailure: const CacheFailure(),
      ),
    );
    await tester.drag(
      find.byKey(const PageStorageKey('statement')),
      const Offset(0, -50),
    );
    verifyNever(() => bloc.add(const StatementNextPageRequested()));
    await tester.tap(find.textContaining('Falha ao carregar mais'));
    verify(() => bloc.add(const StatementNextPageRequested())).called(1);
  });

  testWidgets('digitar envia a busca', (tester) async {
    final bloc = await pump(tester, ready([tx()]));
    await tester.enterText(find.byKey(const Key('search')), 'pad');
    verify(() => bloc.add(const StatementQueryChanged('pad'))).called(1);
  });

  testWidgets('folha de filtros combina tipo, status e período', (
    tester,
  ) async {
    final bloc = await pump(tester, ready([tx()]));
    await tester.tap(find.byKey(const Key('filters')));
    await tester.pumpAndSettle();
    for (final label in ['Saída', 'Pendente', 'Saúde', '30 dias']) {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pump();
    }
    await tester.ensureVisible(find.text('Aplicar filtros'));
    await tester.tap(find.text('Aplicar filtros'));
    await tester.pumpAndSettle();
    verify(
      () => bloc.add(
        const StatementFilterChanged(
          types: {TransactionType.debit},
          statuses: {TransactionStatus.pending},
          categories: {TransactionCategory.health},
          period: LastDays(30),
        ),
      ),
    ).called(1);
  });

  testWidgets('chips rápidos ligam e desligam sem perder os demais filtros', (
    tester,
  ) async {
    const base = TransactionFilter(
      categories: {TransactionCategory.food},
      period: LastDays(7),
    );
    var bloc = await pump(tester, ready([tx()], filter: base));
    await tester.tap(find.text('Enviados'));
    verify(
      () => bloc.add(
        const StatementFilterChanged(
          types: {TransactionType.debit},
          statuses: {},
          categories: {TransactionCategory.food},
          period: LastDays(7),
        ),
      ),
    ).called(1);

    bloc = await pump(
      tester,
      ready([tx()], filter: base.copyWith(types: {TransactionType.debit})),
    );
    await tester.tap(find.text('Enviados'));
    verify(
      () => bloc.add(
        const StatementFilterChanged(
          types: {},
          statuses: {},
          categories: {TransactionCategory.food},
          period: LastDays(7),
        ),
      ),
    ).called(1);
  });

  testWidgets('busca vinda de atalho aparece no campo', (tester) async {
    await pump(
      tester,
      ready([tx()], filter: const TransactionFilter(query: 'padaria')),
    );
    final field = tester.widget<TextField>(find.byKey(const Key('search')));
    expect(field.controller!.text, 'padaria');
  });

  testWidgets('calendário escolhe um intervalo, em qualquer ordem', (
    tester,
  ) async {
    final bloc = await pump(tester, ready([tx()]));
    await tester.tap(find.byKey(const Key('filters')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Escolher datas'));
    await tester.pumpAndSettle();
    expect(find.text('Novembro de 2026'), findsOneWidget);
    await tester.tap(find.byTooltip('Mês anterior'));
    await tester.pump();
    expect(find.text('Outubro de 2026'), findsOneWidget);
    for (final day in [20, 10]) {
      final cell = find.byKey(ValueKey('day-2026-10-$day'));
      await tester.ensureVisible(cell);
      await tester.tap(cell);
      await tester.pump();
    }
    await tester.ensureVisible(find.text('Usar este período'));
    await tester.tap(find.text('Usar este período'));
    await tester.pumpAndSettle();
    expect(find.text('10/10 a 20/10'), findsOneWidget);
    await tester.tap(find.text('Aplicar filtros'));
    await tester.pumpAndSettle();
    verify(
      () => bloc.add(
        const StatementFilterChanged(
          types: {},
          statuses: {},
          period: CustomPeriod(
            CalendarDate(2026, 10, 10),
            CalendarDate(2026, 10, 20),
          ),
        ),
      ),
    ).called(1);
  });

  testWidgets('calendário não deixa avançar nem escolher o futuro', (
    tester,
  ) async {
    await pumpPage(
      tester,
      const Scaffold(
        body: CalendarSheet(
          today: CalendarDate(2026, 12, 1),
          initial: DateSpan(
            CalendarDate(2026, 12, 1),
            CalendarDate(2026, 12, 1),
          ),
          formatters: formatters,
        ),
      ),
    );
    await tester.tap(find.byTooltip('Próximo mês'));
    final future = find.byKey(const ValueKey('day-2026-12-15'));
    await tester.ensureVisible(future);
    await tester.tap(future);
    await tester.pump();
    expect(find.text('Dezembro de 2026'), findsOneWidget);
    expect(find.text('01/12/2026 a 01/12/2026'), findsOneWidget);
  });

  testWidgets('lista longa constrói só o visível', (tester) async {
    usePhone(tester);
    await pump(
      tester,
      ready([for (var i = 0; i < 5000; i++) tx(id: 't$i', description: 'i$i')]),
    );
    expect(find.text('i0'), findsOneWidget);
    expect(find.text('i100', skipOffstage: false), findsNothing);
  });

  for (final dark in [false, true]) {
    testWidgets('acessibilidade no tema ${dark ? 'escuro' : 'claro'}', (
      tester,
    ) async {
      usePhone(tester);
      final handle = tester.ensureSemantics();
      await pump(
        tester,
        ready([tx(), tx(id: 'b', status: TransactionStatus.failed)]),
        dark: dark,
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  }

  testWidgets('fonte a 200% não estoura o layout', (tester) async {
    usePhone(tester);
    await pump(
      tester,
      ready([
        tx(cents: 999999999, description: 'Descrição bem comprida ' * 4),
      ], filter: const TransactionFilter(query: 'descrição')),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
  });
}
