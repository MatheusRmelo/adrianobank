import 'dart:async';

import 'package:adrianobank/core/database/app_database.dart';
import 'package:adrianobank/core/error/failure.dart';
import 'package:adrianobank/core/money/money.dart';
import 'package:adrianobank/core/result/result.dart';
import 'package:adrianobank/features/market/data/market_local_datasource.dart';
import 'package:adrianobank/features/market/domain/asset_position.dart';
import 'package:adrianobank/features/market/domain/market.dart';
import 'package:adrianobank/features/market/presentation/market_cubit.dart';
import 'package:adrianobank/features/transactions/data/ledger_dtos.dart';
import 'package:adrianobank/features/transactions/data/ledger_local_datasource.dart';
import 'package:adrianobank/features/transactions/domain/transaction.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/ledgers.dart';
import '../../helpers/mocks.dart';

Decimal d(String text) => Decimal.parse(text);

void main() {
  var day = 0;
  setUp(() => day = 0);
  Trade trade(String quantity, int cents, {bool buy = true}) => Trade(
    isBuy: buy,
    quantity: d(quantity),
    amount: Money(cents),
    at: DateTime.utc(2026, 1, ++day),
  );
  AssetPosition position(
    String quantity,
    List<Trade> trades, {
    String? price,
  }) => AssetPosition.of(
    AssetLedger(quantity: d(quantity), trades: trades),
    price == null
        ? null
        : Quote(
            asset: CryptoAsset.bitcoin,
            price: d(price),
            updatedAt: DateTime.utc(2026),
          ),
  );

  test('preço médio ponderado, valor e resultado', () {
    final p = position('3', [
      trade('1', 10000),
      trade('2', 50000),
    ], price: '250');
    expect(p.cost, const Money(60000));
    expect(p.averagePrice, const Money(20000));
    expect(p.value, const Money(75000));
    expect(p.result, const Money(15000));
    expect(p.resultPercent, d('25'));
  });

  test('prejuízo e dízima periódica', () {
    final p = position('3', [trade('3', 10000)], price: '22.22');
    expect(p.averagePrice, const Money(3333));
    expect(p.result, const Money(6666 - 10000));
    expect(p.resultPercent, d('-33.34'));
  });

  test('venda reduz o custo na proporção, sem mudar o preço médio', () {
    final p = position('1', [trade('3', 30000), trade('2', 99999, buy: false)]);
    expect(p.cost, const Money(10000));
    expect(p.averagePrice, const Money(10000));
  });

  test('vender tudo e recomprar recomeça o custo', () {
    final p = position('1', [
      trade('1', 10000),
      trade('1', 20000, buy: false),
      trade('1', 50000),
    ]);
    expect(p.averagePrice, const Money(50000));
  });

  test('três vendas de um terço zeram o custo, sem sobra', () {
    final p = position('0', [
      trade('3', 10000),
      for (var i = 0; i < 3; i++) trade('1', 1, buy: false),
    ]);
    expect(p.cost, Money.zero);
    expect(p.averagePrice, isNull);
    expect(p.resultPercent, isNull);
  });

  test('a ordem de chegada não importa, a data sim', () {
    final buy = trade('1', 10000);
    final sell = trade('1', 10000, buy: false);
    final again = trade('1', 30000);
    expect(position('1', [again, sell, buy]).averagePrice, const Money(30000));
  });

  test('operações que não explicam a posição: custo desconhecido', () {
    for (final p in [
      position('2', [trade('1', 100)], price: '1'),
      position('1', const [], price: '1'),
      position('0', [trade('1', 100, buy: false)], price: '1'),
    ]) {
      expect(p.cost, isNull);
      expect(p.result, isNull);
      expect(p.resultPercent, isNull);
    }
  });

  test('sem cotação, custo continua visível', () {
    final p = position('1', [trade('1', 100)]);
    expect(p.value, isNull);
    expect(p.result, isNull);
    expect(p.cost, const Money(100));
  });

  test('banco: só operações concluídas do ativo', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    Transaction operation(
      String id,
      String asset,
      TransactionStatus status, {
      TransactionType type = TransactionType.debit,
    }) => Transaction(
      id: id,
      description: 'x',
      amount: const Money(100),
      type: type,
      status: status,
      occurredAt: DateTime.utc(2026),
      category: TransactionCategory.crypto,
      method: 'saldo',
      trade: CryptoTrade(
        assetId: asset,
        quantity: d('0.5'),
        unitPrice: const Money(200),
      ),
    );
    await LedgerLocalDataSource(db).replace(
      ledger(
        [
          operation('a', 'bitcoin', TransactionStatus.completed),
          operation('b', 'bitcoin', TransactionStatus.failed),
          operation('c', 'solana', TransactionStatus.completed),
          operation(
            'd',
            'bitcoin',
            TransactionStatus.completed,
            type: TransactionType.credit,
          ),
        ],
        positions: [PositionDto('bitcoin', d('0.5'))],
      ),
      DateTime.utc(2026),
    );
    final local = MarketLocalDataSource(db);
    final bitcoin = await local.watchAsset(CryptoAsset.bitcoin).first;
    expect(bitcoin.quantity, d('0.5'));
    expect(bitcoin.trades.map((t) => t.isBuy), [true, false]);
    final ethereum = await local.watchAsset(CryptoAsset.ethereum).first;
    expect(ethereum.quantity, Decimal.zero);
    expect(ethereum.trades, isEmpty);
  });

  test('cubit: falha de cotação ou de leitura mantém o que já tem', () async {
    final repository = MockMarket();
    final source = StreamController<Result<AssetLedger>>();
    when(() => repository.watchAsset(CryptoAsset.bitcoin))
        .thenAnswer((_) => source.stream);
    when(() => repository.quotes(force: false))
        .thenAnswer((_) async => const Err(NetworkFailure()));
    final cubit = AssetPositionCubit(repository, CryptoAsset.bitcoin);
    expect(cubit.state.position, isNull);
    source.add(Ok(AssetLedger(quantity: d('1'), trades: [trade('1', 100)])));
    await cubit.load();
    await pumpEventQueue();
    expect(cubit.state.position!.cost, const Money(100));
    expect(cubit.state.position!.value, isNull);

    when(() => repository.quotes(force: false)).thenAnswer(
      (_) async => Ok(
        Cached([
          Quote(
            asset: CryptoAsset.bitcoin,
            price: d('3'),
            updatedAt: DateTime.utc(2026),
          ),
        ], fetchedAt: DateTime.utc(2026)),
      ),
    );
    await cubit.load();
    source.add(const Err(CacheFailure()));
    await pumpEventQueue();
    expect(cubit.state.failure, const CacheFailure());
    expect(cubit.state.position!.result, const Money(200));
    await cubit.close();
    expect(source.hasListener, isFalse);
  });
}
