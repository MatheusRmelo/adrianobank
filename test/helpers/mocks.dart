import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';

import 'package:adrianobank/core/money/money.dart';
import 'package:adrianobank/core/share/image_sharer.dart';
import 'package:adrianobank/core/storage/secure_store.dart';
import 'package:adrianobank/core/time/period.dart';
import 'package:adrianobank/features/market/domain/market.dart';
import 'package:adrianobank/features/market/domain/market_repository.dart';
import 'package:adrianobank/features/preferences/domain/authenticator.dart';
import 'package:adrianobank/features/preferences/domain/preferences.dart';
import 'package:adrianobank/features/transactions/domain/ledger.dart';
import 'package:adrianobank/features/transactions/domain/transaction_filter.dart';
import 'package:adrianobank/features/transactions/domain/transaction_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockTransactions extends Mock implements TransactionRepository {}

class MockMarket extends Mock implements MarketRepository {}

class MemoryPreferences implements PreferencesRepository {
  MemoryPreferences([this.saved = const Preferences()]);

  Preferences saved;

  @override
  Preferences load() => saved;

  @override
  Future<void> save(Preferences preferences) async => saved = preferences;
}

class FakeAuthenticator implements Authenticator {
  AuthResult result = AuthResult.success;
  int calls = 0;
  final List<AuthPurpose> purposes = [];

  /// Quando definido, a autenticação fica pendente.
  Completer<AuthResult>? gate;

  @override
  Future<AuthResult> authenticate(AuthPurpose purpose) async {
    calls++;
    purposes.add(purpose);
    return gate == null ? result : gate!.future;
  }
}

class MemorySecureStore implements SecureStore {
  MemorySecureStore([this.values = const {}]);

  Map<String, String> values;
  bool broken = false;

  @override
  Future<String?> read(String key) async {
    if (broken) throw Exception('keystore');
    return values[key];
  }

  @override
  Future<void> write(String key, String value) async {
    if (broken) throw Exception('keystore');
    values = {...values, key: value};
  }
}

class FakeSharer implements ImageSharer {
  bool succeeds = true;
  Uint8List? bytes;
  String? fileName;

  @override
  Future<bool> sharePng(
    Uint8List bytes,
    String fileName, {
    Rect? origin,
  }) async {
    this.bytes = bytes;
    this.fileName = fileName;
    return succeeds;
  }
}

final testMeta = LedgerMeta(
  openingBalance: const Money(100000),
  syncedAt: DateTime.utc(2026, 11, 30, 15),
  inconsistentItems: 0,
);

void registerFallbacks() {
  registerFallbackValue(const TransactionFilter());
  registerFallbackValue(UtcRange(DateTime.utc(2026), DateTime.utc(2027)));
  registerFallbackValue(CryptoAsset.bitcoin);
}
