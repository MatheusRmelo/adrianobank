import 'package:adrianobank/core/money/money.dart';
import 'package:adrianobank/core/time/period.dart';
import 'package:adrianobank/features/market/domain/market.dart';
import 'package:adrianobank/features/market/domain/market_repository.dart';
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
