import 'package:adrianobank/core/money/money.dart';
import 'package:adrianobank/features/market/domain/market.dart';
import 'package:adrianobank/features/market/domain/portfolio.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Position position(CryptoAsset asset, String quantity) =>
      Position(asset, Decimal.parse(quantity));
  Quote quote(CryptoAsset asset, String price) => Quote(
    asset: asset,
    price: Decimal.parse(price),
    updatedAt: DateTime.utc(2026),
  );

  test('arredonda por ativo e o total bate com as linhas', () {
    final portfolio = Portfolio.estimate(
      [
        position(CryptoAsset.bitcoin, '0.005'),
        position(CryptoAsset.ethereum, '0.005'),
      ],
      [quote(CryptoAsset.bitcoin, '1'), quote(CryptoAsset.ethereum, '1')],
    );
    expect(portfolio.holdings.map((h) => h.value), const [Money(1), Money(1)]);
    expect(portfolio.total, const Money(2));
  });

  test('cotação ausente não vira zero', () {
    final portfolio = Portfolio.estimate(
      [position(CryptoAsset.bitcoin, '1'), position(CryptoAsset.solana, '1')],
      [quote(CryptoAsset.bitcoin, '100')],
    );
    expect(portfolio.holdings.last.value, isNull);
    expect(portfolio.total, isNull);
  });

  test('carteira vazia vale zero', () {
    expect(Portfolio.estimate(const [], const []).total, Money.zero);
  });

  test('um satoshi e quantidade com 8 casas', () {
    final portfolio = Portfolio.estimate(
      [position(CryptoAsset.bitcoin, '0.00000001')],
      [quote(CryptoAsset.bitcoin, '500000')],
    );
    expect(portfolio.total, const Money(1));
  });

  test('id desconhecido não é ativo', () {
    expect(CryptoAsset.byId('doge'), isNull);
    expect(CryptoAsset.byId('solana'), CryptoAsset.solana);
  });
}
