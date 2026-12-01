import 'package:adrianobank/core/database/app_database.dart';
import 'package:adrianobank/core/money/money.dart';
import 'package:adrianobank/core/time/period.dart';
import 'package:adrianobank/features/transactions/data/ledger_local_datasource.dart';
import 'package:adrianobank/features/transactions/domain/ledger.dart';
import 'package:adrianobank/features/transactions/domain/transaction.dart';
import 'package:adrianobank/features/transactions/domain/transaction_filter.dart';
import 'package:adrianobank/features/transactions/domain/transaction_repository.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';
import '../../helpers/ledgers.dart';

void main() {
  late AppDatabase db;
  late LedgerLocalDataSource local;
  final syncedAt = DateTime.utc(2026, 11, 30, 15);
  final everything = UtcRange(DateTime.utc(2000), DateTime.utc(2100));

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    local = LedgerLocalDataSource(db);
  });
  tearDown(() => db.close());

  Future<List<String>> ids(TransactionFilter filter, {UtcRange? range}) async =>
      (await local.page(
        filter: filter,
        limit: 100,
        range: range,
      )).items.map((t) => t.id).toList();

  test('preserva todos os campos, inclusive a operação cripto', () async {
    final original = Transaction(
      id: 'a',
      description: 'Compra de Bitcoin',
      amount: const Money(33000),
      type: TransactionType.debit,
      status: TransactionStatus.completed,
      occurredAt: DateTime.utc(2026, 11, 15, 15, 0, 7),
      category: TransactionCategory.crypto,
      method: 'saldo',
      counterparty: 'Corretora',
      trade: CryptoTrade(
        assetId: 'bitcoin',
        quantity: Decimal.parse('0.00080001'),
        unitPrice: const Money(41250000),
      ),
    );
    await local.replace(ledger([original]), syncedAt);
    final loaded = await local.watchById('a').first;
    expect(loaded, original);
    expect(loaded!.occurredAt.isUtc, isTrue);
    expect(await local.watchById('x').first, isNull);
  });

  test('nunca sincronizado é diferente de vazio', () async {
    expect(await local.watchMeta().first, isNull);
    expect(await local.snapshot(everything, 5), isNull);
    await local.replace(ledger([]), syncedAt);
    expect((await local.snapshot(everything, 5))!.recent, isEmpty);
  });

  test('falha no meio da troca mantém o conjunto anterior', () async {
    await local.replace(ledger([tx(id: 'antigo')], opening: 5), syncedAt);
    await expectLater(
      local.replace(
        ledger([tx(id: 'dup'), tx(id: 'dup')], opening: 9),
        syncedAt,
      ),
      throwsA(anything),
    );
    expect(await ids(const TransactionFilter()), ['antigo']);
    expect((await local.watchMeta().first)!.openingBalance, const Money(5));
  });

  test('nova sincronização remove itens e atualiza status', () async {
    await local.replace(
      ledger([tx(id: 'a', status: TransactionStatus.pending), tx(id: 'b')]),
      syncedAt,
    );
    await local.replace(ledger([tx(id: 'a')]), syncedAt);
    expect(await ids(const TransactionFilter()), ['a']);
    expect(
      (await local.watchById('a').first)!.status,
      TransactionStatus.completed,
    );
  });

  group('paginação', () {
    test('mesmo instante na fronteira: sem repetir nem pular', () async {
      await local.replace(
        ledger([for (var i = 0; i < 7; i++) tx(id: 't$i')]),
        syncedAt,
      );
      final seen = <String>[];
      PageCursor? cursor;
      do {
        final page = await local.page(
          filter: const TransactionFilter(),
          limit: 2,
          after: cursor,
        );
        seen.addAll(page.items.map((t) => t.id));
        cursor = page.next;
      } while (cursor != null);
      expect(seen, ['t6', 't5', 't4', 't3', 't2', 't1', 't0']);
    });

    test('página exata não anuncia próxima', () async {
      await local.replace(ledger([tx(id: 'a'), tx(id: 'b')]), syncedAt);
      final page = await local.page(
        filter: const TransactionFilter(),
        limit: 2,
      );
      expect(page.next, isNull);
    });
  });

  group('filtros', () {
    setUp(
      () => local.replace(
        ledger([
          tx(id: 'a', description: 'Café São João 100%'),
          tx(id: 'b', type: TransactionType.credit, description: 'Salário'),
          tx(id: 'c', status: TransactionStatus.pending),
          tx(id: 'd', at: DateTime.utc(2026, 11, 1)),
        ]),
        syncedAt,
      ),
    );

    test('tipo e status combinados', () async {
      expect(
        await ids(
          const TransactionFilter(
            types: {TransactionType.debit},
            statuses: {TransactionStatus.pending},
          ),
        ),
        ['c'],
      );
      expect(
        await ids(
          const TransactionFilter(
            types: {TransactionType.credit},
            statuses: {TransactionStatus.pending},
          ),
        ),
        isEmpty,
      );
    });

    test('período inclui o início e exclui o fim', () async {
      final at = DateTime.utc(2026, 11, 1);
      expect(
        await ids(
          const TransactionFilter(),
          range: UtcRange(at, DateTime.utc(2026, 11, 2)),
        ),
        ['d'],
      );
      expect(
        await ids(
          const TransactionFilter(),
          range: UtcRange(DateTime.utc(2026, 10), at),
        ),
        isEmpty,
      );
    });

    test('busca ignora acento e caixa', () async {
      expect(await ids(const TransactionFilter(query: 'CAFE sao')), ['a']);
      expect(await ids(const TransactionFilter(query: 'SALÁRIO')), ['b']);
    });

    test('categoria', () async {
      Future<int> count(TransactionCategory category) async =>
          (await ids(TransactionFilter(categories: {category}))).length;
      expect(await count(TransactionCategory.food), 4);
      expect(await count(TransactionCategory.home), 0);
    });

    test('curingas e SQL são texto comum', () async {
      expect(await ids(const TransactionFilter(query: '%')), ['a']);
      expect(await ids(const TransactionFilter(query: '_')), isEmpty);
      expect(await ids(const TransactionFilter(query: "' OR 1=1 --")), isEmpty);
    });
  });

  test('somas agrupadas e recentes em ordem', () async {
    await local.replace(
      ledger([
        tx(id: 'a', cents: 1),
        tx(id: 'b', cents: 2),
        tx(
          id: 'c',
          cents: 4,
          type: TransactionType.credit,
          at: DateTime.utc(2026, 12),
        ),
      ], opening: 10),
      syncedAt,
    );
    final snapshot = (await local.snapshot(everything, 2))!;
    expect(snapshot.sums, hasLength(2));
    expect(
      snapshot.sums,
      contains(
        const LedgerSum(
          TransactionType.debit,
          TransactionStatus.completed,
          Money(3),
        ),
      ),
    );
    expect(snapshot.recent.map((t) => t.id), ['c', 'b']);
    expect(snapshot.meta.openingBalance, const Money(10));
  });
}
