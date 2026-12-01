import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import 'app_database.dart';

/// Guarda a chave do banco fora do arquivo que ela protege.
abstract interface class KeyStore {
  Future<String?> read();

  Future<void> write(String key);
}

class SecureKeyStore implements KeyStore {
  const SecureKeyStore([this._storage = const FlutterSecureStorage()]);

  static const _name = 'database_key';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _name);

  @override
  Future<void> write(String key) => _storage.write(key: _name, value: key);
}

/// Abre o banco criptografado. O conteúdo é só cache: se a chave se perder ou
/// o arquivo estiver corrompido, ele é recriado e sincronizado de novo.
class EncryptedDatabase {
  EncryptedDatabase(this._keys, {Random? random})
    : _random = random ?? Random.secure();

  static final _validKey = RegExp(r'^[0-9a-f]{64}$');

  final KeyStore _keys;
  final Random _random;

  Future<AppDatabase> open() async {
    final directory = await getApplicationSupportDirectory();
    return openFile(File(p.join(directory.path, 'adrianobank.db')));
  }

  Future<AppDatabase> openFile(File file) async {
    final key = await _loadKey();
    try {
      _verify(file.path, key);
    } on SqliteException {
      _deleteFiles(file);
      _verify(file.path, key);
    }
    return AppDatabase(
      NativeDatabase.createInBackground(
        file,
        setup: (database) => applyKey(database, key),
      ),
    );
  }

  Future<String> _loadKey() async {
    String? stored;
    try {
      stored = await _keys.read();
    } on Exception {
      // Keystore invalidado (ex.: restauração): gera outra chave.
    }
    if (stored != null && _validKey.hasMatch(stored)) return stored;
    final key = [
      for (var i = 0; i < 32; i++)
        _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
    await _keys.write(key);
    return key;
  }

  static void _verify(String path, String key) {
    final database = sqlite3.open(path);
    try {
      applyKey(database, key);
      database.select('SELECT count(*) FROM sqlite_master');
    } finally {
      database.close();
    }
  }

  static void applyKey(Database database, String key) {
    // Sem a extensão, PRAGMA key seria ignorado e o arquivo ficaria aberto.
    if (database.select('PRAGMA cipher').isEmpty) {
      throw StateError('SQLite sem suporte a criptografia.');
    }
    database.execute('PRAGMA key = "x\'$key\'"');
  }

  static void _deleteFiles(File file) {
    for (final suffix in ['', '-wal', '-shm', '-journal']) {
      final target = File('${file.path}$suffix');
      if (target.existsSync()) target.deleteSync();
    }
  }
}
