import 'package:adrianobank/app/app.dart';
import 'package:adrianobank/core/error/failure.dart';
import 'package:adrianobank/core/money/money.dart';
import 'package:adrianobank/core/network/mock_scenario.dart';
import 'package:adrianobank/core/time/calendar_date.dart';
import 'package:adrianobank/core/widgets/state_views.dart';
import 'package:adrianobank/features/market/domain/market.dart';
import 'package:adrianobank/features/market/presentation/asset_detail_page.dart';
import 'package:adrianobank/features/market/presentation/market_cubit.dart';
import 'package:adrianobank/features/market/presentation/market_page.dart';
import 'package:adrianobank/features/onboarding/presentation/onboarding_page.dart';
import 'package:adrianobank/features/preferences/domain/preferences.dart';
import 'package:adrianobank/features/preferences/presentation/preferences_cubit.dart';
import 'package:adrianobank/features/preferences/presentation/profile_page.dart';
import 'package:adrianobank/features/transactions/presentation/sync/sync_cubit.dart';
import 'package:adrianobank/features/transactions/presentation/transaction_labels.dart';
import 'package:adrianobank/features/transactions/domain/transaction.dart';
import 'package:adrianobank/features/transactions/presentation/detail/transaction_detail_cubit.dart';
import 'package:adrianobank/features/transactions/presentation/detail/transaction_detail_page.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/fakes.dart';
import 'pump.dart';

class _Detail extends MockCubit<TransactionDetailState>
    implements TransactionDetailCubit {}

class _Market extends MockCubit<MarketState> implements MarketCubit {}

class _History extends MockCubit<AssetHistoryState>
    implements AssetHistoryCubit {}

void main() {
  group('detalhes', () {
    late _Detail cubit;
    Transaction? similar;

    Future<void> pump(
      WidgetTester tester,
      TransactionDetailState state, {
      double textScale = 1,
    }) {
      cubit = _Detail();
      when(() => cubit.state).thenReturn(state);
      return pumpPage(
        tester,
        TransactionDetailPage(
          formatters: formatters,
          onOpenSimilar: (item) => similar = item,
        ),
        blocs: [BlocProvider<TransactionDetailCubit>.value(value: cubit)],
        textScale: textScale,
      );
    }

    testWidgets('carregando', (tester) async {
      await pump(tester, const DetailLoading());
      expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
    });

    testWidgets('não encontrada', (tester) async {
      await pump(tester, const DetailNotFound());
      expect(find.text('Transação não encontrada'), findsOneWidget);
    });

    testWidgets('erro com nova tentativa', (tester) async {
      await pump(tester, const DetailFailure(CacheFailure()));
      await tester.tap(find.text('Tentar novamente'));
      verify(cubit.load).called(1);
    });

    testWidgets('exibe os campos e copia o identificador', (tester) async {
      usePhone(tester);
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied =
                (call.arguments as Map<Object?, Object?>)['text'] as String?;
          }
          return null;
        },
      );
      await pump(
        tester,
        DetailReady(
          Transaction(
            id: 'tx-9',
            description: 'Compra de Bitcoin',
            amount: const Money(33000),
            type: TransactionType.debit,
            status: TransactionStatus.completed,
            occurredAt: DateTime.utc(2026, 11, 15, 15),
            category: TransactionCategory.crypto,
            method: 'saldo',
            counterparty: 'Corretora',
            trade: CryptoTrade(
              assetId: 'bitcoin',
              quantity: Decimal.parse('0.0008'),
              unitPrice: const Money(41250000),
            ),
          ),
        ),
      );
      for (final text in [
        'Compra de Bitcoin',
        '- R\$ 330,00',
        'Saída',
        'Concluída',
        '15/11/2026 às 12:00',
        'Saldo em conta',
        'Corretora',
        '0,0008',
        'R\$ 412.500,00',
        'tx-9',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      await tester.ensureVisible(find.byKey(const Key('copy')));
      await tester.tap(find.byKey(const Key('copy')));
      await tester.pump();
      expect(copied, 'tx-9');
      expect(find.text('Identificador copiado'), findsOneWidget);
      expect(find.text('O valor saiu do seu saldo.'), findsOneWidget);

      await tester.ensureVisible(find.text('Copiar comprovante'));
      await tester.tap(find.text('Copiar comprovante'));
      await tester.pump();
      expect(copied, contains('- R\$ 330,00'));
      expect(copied, contains('Identificador: tx-9'));

      await tester.ensureVisible(find.text('Ver transações parecidas'));
      await tester.tap(find.text('Ver transações parecidas'));
      expect(similar?.id, 'tx-9');
      // Deixa os avisos terminarem.
      await tester.pumpAndSettle(const Duration(seconds: 3));
      expect(find.text('Comprovante copiado'), findsNothing);
    });

    testWidgets('fonte a 200%', (tester) async {
      usePhone(tester);
      await pump(tester, DetailReady(tx(cents: 999999999)), textScale: 2);
      expect(tester.takeException(), isNull);
    });
  });

  group('cripto', () {
    final positions = [Position(CryptoAsset.bitcoin, Decimal.parse('0.5'))];
    final quotes = [
      Quote(
        asset: CryptoAsset.bitcoin,
        price: Decimal.parse('1000.01'),
        change24h: Decimal.parse('-1.256'),
        updatedAt: DateTime.utc(2026, 11, 30, 15),
      ),
    ];
    final fetchedAt = DateTime.utc(2026, 11, 30, 15);
    late _Market cubit;

    Future<void> pump(
      WidgetTester tester,
      MarketState state, {
      double textScale = 1,
    }) {
      cubit = _Market();
      when(() => cubit.state).thenReturn(state);
      when(() => cubit.load(force: any(named: 'force')))
          .thenAnswer((_) async {});
      return pumpPage(
        tester,
        MarketPage(
          formatters: formatters,
          onOpenAsset: (_) {},
          onOpenTrades: () {},
          onOpenAttribution: () {},
        ),
        blocs: [BlocProvider<MarketCubit>.value(value: cubit)],
        textScale: textScale,
      );
    }

    testWidgets('carregando', (tester) async {
      await pump(tester, const MarketState());
      expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
    });

    testWidgets('vazio', (tester) async {
      await pump(tester, const MarketState(positions: []));
      expect(find.text('Você ainda não tem cripto'), findsOneWidget);
    });

    testWidgets('erro sem cotação não mostra zero', (tester) async {
      await pump(
        tester,
        MarketState(
          positions: positions,
          failure: const RateLimitFailure(retryAfter: Duration(seconds: 60)),
        ),
      );
      expect(find.text('Indisponível'), findsOneWidget);
      expect(find.textContaining('60 s'), findsOneWidget);
      await tester.tap(find.text('Tentar novamente'));
      verify(() => cubit.load(force: true)).called(1);
    });

    testWidgets('estimativa separada do saldo e com crédito', (tester) async {
      await pump(
        tester,
        MarketState(
          positions: positions,
          quotes: Cached(quotes, fetchedAt: fetchedAt),
        ),
      );
      expect(find.text('R\$ 500,01'), findsNWidgets(2));
      expect(find.textContaining('Não faz parte do saldo'), findsOneWidget);
      expect(find.textContaining('-1,26% em 24 h'), findsOneWidget);
      expect(find.text('Data provided by CoinGecko'), findsOneWidget);
    });

    testWidgets('cotação desatualizada é sinalizada', (tester) async {
      await pump(
        tester,
        MarketState(
          positions: positions,
          quotes: Cached(quotes, fetchedAt: fetchedAt, isStale: true),
        ),
      );
      expect(find.textContaining('Não foi possível atualizar'), findsOneWidget);
    });

    testWidgets('fonte a 200%', (tester) async {
      usePhone(tester);
      await pump(
        tester,
        MarketState(
          positions: positions,
          quotes: Cached(quotes, fetchedAt: fetchedAt),
        ),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
    });

    Future<_History> pumpHistory(
      WidgetTester tester,
      AssetHistoryState state,
    ) async {
      final history = _History();
      when(() => history.state).thenReturn(state);
      when(history.load).thenAnswer((_) async {});
      await pumpPage(
        tester,
        const AssetDetailPage(
          asset: CryptoAsset.bitcoin,
          formatters: formatters,
        ),
        blocs: [BlocProvider<AssetHistoryCubit>.value(value: history)],
      );
      return history;
    }

    testWidgets('histórico: carregando e erro', (tester) async {
      await pumpHistory(tester, const AssetHistoryState());
      expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
      final history = await pumpHistory(
        tester,
        const AssetHistoryState(failure: NetworkFailure()),
      );
      await tester.tap(find.text('Tentar novamente'));
      verify(history.load).called(1);
    });

    testWidgets('histórico: tocar no gráfico seleciona o ponto', (
      tester,
    ) async {
      await pumpHistory(
        tester,
        AssetHistoryState(
          history: Cached(
            [
              PricePoint(DateTime.utc(2026, 11, 1), Decimal.fromInt(10)),
              PricePoint(DateTime.utc(2026, 11, 2), Decimal.fromInt(20)),
            ],
            fetchedAt: fetchedAt,
            isStale: true,
          ),
        ),
      );
      expect(find.text('R\$ 20,00'), findsOneWidget);
      expect(find.textContaining('desatualizado'), findsOneWidget);
      final chart = tester.getRect(
        find.bySemanticsLabel(RegExp('Preço nos últimos 30 dias')),
      );
      await tester.tapAt(Offset(chart.left + 2, chart.center.dy));
      await tester.pump();
      expect(find.text('R\$ 10,00'), findsOneWidget);
    });
  });

  group('perfil', () {
    Widget page({MockController? mock}) =>
        ProfilePage(formatters: formatters, onOpenTutorial: () {}, mock: mock);

    testWidgets('cenário simulado só aparece em dev', (tester) async {
      await pumpPage(tester, page());
      expect(find.textContaining('Cenário'), findsNothing);

      final mock = MockController();
      final sync = syncWith(const SyncState());
      await pumpPage(tester, page(mock: mock), sync: sync);
      await tester.scrollUntilVisible(find.text('Offline'), 100);
      await tester.ensureVisible(find.text('Offline'));
      await tester.pump();
      await tester.tap(find.text('Offline'));
      expect(mock.scenario, MockScenario.offline);
      verify(sync.refresh).called(1);
    });

    testWidgets('altera privacidade e tema', (tester) async {
      await pumpPage(tester, page());
      final context = tester.element(find.byType(ProfilePage));
      final cubit = context.read<PreferencesCubit>();
      await tester.tap(find.text('Ocultar valores'));
      await tester.tap(find.text('Escuro'));
      await tester.pump();
      expect(cubit.state.hideBalance, isTrue);
      expect(cubit.state.theme, AppThemeMode.dark);
    });

    for (final dark in [false, true]) {
      testWidgets('acessibilidade (escuro: $dark)', (tester) async {
        usePhone(tester);
        final handle = tester.ensureSemantics();
        await pumpPage(tester, page(mock: MockController()), dark: dark);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });
    }

    testWidgets('fonte a 200%', (tester) async {
      usePhone(tester);
      await pumpPage(tester, page(mock: MockController()), textScale: 2);
      expect(tester.takeException(), isNull);
    });
  });

  group('tutorial', () {
    Future<void> pump(
      WidgetTester tester, {
      void Function(bool)? onChoose,
      VoidCallback? onSkip,
      double textScale = 1,
    }) => pumpPage(
      tester,
      OnboardingPage(onChoose: onChoose ?? (_) {}, onSkip: onSkip ?? () {}),
      textScale: textScale,
    );

    Future<void> next(WidgetTester tester) async {
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
    }

    for (final (label, hide) in [
      ('Mostrar meus valores', false),
      ('Começar com valores ocultos', true),
    ]) {
      testWidgets('quatro passos até "$label"', (tester) async {
        usePhone(tester);
        bool? chosen;
        await pump(tester, onChoose: (value) => chosen = value);
        for (var i = 0; i < 3; i++) {
          await next(tester);
        }
        expect(find.text('Continuar'), findsNothing);
        await tester.tap(find.text(label));
        expect(chosen, hide);
      });
    }

    testWidgets('pode ser pulado', (tester) async {
      var skipped = 0;
      await pump(tester, onSkip: () => skipped++);
      await tester.tap(find.text('Pular'));
      expect(skipped, 1);
    });

    testWidgets('volta um passo pelo botão e pelo sistema', (tester) async {
      usePhone(tester);
      await pump(tester);
      await next(tester);
      await next(tester);
      expect(find.text('Cripto fica à parte'), findsOneWidget);
      await tester.tap(find.byTooltip('Passo anterior'));
      await tester.pumpAndSettle();
      expect(find.text('Ache qualquer transação'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Seu dinheiro, sem conta de cabeça'), findsOneWidget);
    });

    testWidgets('acessibilidade e fonte a 200% em todos os passos', (
      tester,
    ) async {
      usePhone(tester);
      final handle = tester.ensureSemantics();
      await pump(tester);
      for (var i = 0; i < 4; i++) {
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        if (i < 3) await next(tester);
      }
      handle.dispose();
      await tester.pumpWidget(const SizedBox());
      await pump(tester, textScale: 2);
      for (var i = 0; i < 4; i++) {
        expect(tester.takeException(), isNull);
        if (i < 3) await next(tester);
      }
    });
  });

  test('todo status tem explicação do efeito no saldo', () {
    for (final status in TransactionStatus.values) {
      for (final type in TransactionType.values) {
        expect(
          statusExplanation(tx(status: status, type: type)),
          contains('saldo'),
        );
      }
    }
  });

  testWidgets('ambiente inválido mostra tela de erro', (tester) async {
    await tester.pumpWidget(const StartupErrorApp(message: 'API_KEY ausente'));
    expect(find.text('API_KEY ausente'), findsOneWidget);
  });

  test('toda falha tem mensagem para o usuário', () {
    for (final failure in const <Failure>[
      NetworkFailure(),
      TimeoutFailure(),
      RateLimitFailure(),
      UnauthorizedFailure(),
      ServerFailure(),
      InvalidDataFailure(),
      CacheFailure(),
      CancelledFailure(),
      UnexpectedFailure(),
    ]) {
      expect(failureMessage(failure), isNotEmpty);
    }
  });

  group('Formatters', () {
    for (final (cents, text) in [
      (0, 'R\$ 0,00'),
      (5, 'R\$ 0,05'),
      (-5, '-R\$ 0,05'),
      (100000, 'R\$ 1.000,00'),
      (99999, 'R\$ 999,99'),
      (9007199254740993, 'R\$ 90.071.992.547.409,93'),
      (-9223372036854775808, '-R\$ 92.233.720.368.547.758,08'),
    ]) {
      test('$cents centavos', () {
        expect(formatters.money(Money(cents)), text);
      });
    }

    test('percentual e datas', () {
      expect(formatters.percent(Decimal.parse('1.5')), '+1,50%');
      expect(formatters.date(const CalendarDate(2026, 2, 3)), '03/02/2026');
    });
  });
}
