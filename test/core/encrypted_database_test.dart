import 'dart:io';

import 'package:adrianobank/core/database/encrypted_database.dart';
import 'package:adrianobank/features/transactions/data/ledger_local_datasource.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import '../helpers/ledgers.dart';
import '../helpers/fakes.dart';

class _MemoryKeys implements KeyStore {
  String? key;
  bool broken = false;

  @override
  Future<String?> read() async {
    if (broken) throw Exception('keystore');
    return key;
  }

  @override
  Future<void> write(String value) async => key = value;
}

void main() {
  late Directory directory;
  late File file;
  late _MemoryKeys keys;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('adrianobank');
    file = File('${directory.path}/test.db');
    keys = _MemoryKeys();
  });
  tearDown(() => directory.deleteSync(recursive: true));

  Future<void> write() async {
    final db = await EncryptedDatabase(keys).openFile(file);
    await LedgerLocalDataSource(db).replace(
      ledger([tx(description: 'SEGREDO_EM_CLARO')]),
      DateTime.utc(2026),
    );
    await db.close();
  }

  Future<bool> hasData() async {
    final db = await EncryptedDatabase(keys).openFile(file);
    final meta = await LedgerLocalDataSource(db).watchMeta().first;
    await db.close();
    return meta != null;
  }

  test('o arquivo não contém texto em claro nem abre sem a chave', () async {
    await write();
    final content = String.fromCharCodes(file.readAsBytesSync());
    expect(content, isNot(contains('SEGREDO_EM_CLARO')));
    expect(content, isNot(startsWith('SQLite format 3')));

    final raw = sqlite3.open(file.path);
    addTearDown(raw.close);
    expect(
      () => raw.select('SELECT count(*) FROM sqlite_master'),
      throwsA(isA<SqliteException>()),
    );
  });

  test('a chave tem 256 bits e os dados sobrevivem à reabertura', () async {
    await write();
    expect(keys.key, matches(RegExp(r'^[0-9a-f]{64}$')));
    expect(await hasData(), isTrue);
  });

  test('chave perdida recria o cache', () async {
    await write();
    keys.key = null;
    expect(await hasData(), isFalse);
  });

  test('keystore com erro recria o cache', () async {
    await write();
    keys.broken = true;
    expect(await hasData(), isFalse);
  });

  test('arquivo corrompido recria o cache', () async {
    file.writeAsStringSync('lixo' * 4096);
    expect(await hasData(), isFalse);
  });
}
