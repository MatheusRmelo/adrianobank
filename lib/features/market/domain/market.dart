import 'package:decimal/decimal.dart';
import 'package:equatable/equatable.dart';

/// Ativos suportados. O id é o usado pela CoinGecko.
enum CryptoAsset {
  bitcoin('bitcoin', 'Bitcoin', 'BTC'),
  ethereum('ethereum', 'Ethereum', 'ETH'),
  solana('solana', 'Solana', 'SOL');

  const CryptoAsset(this.id, this.label, this.symbol);

  final String id;
  final String label;
  final String symbol;

  static CryptoAsset? byId(String id) =>
      values.where((asset) => asset.id == id).firstOrNull;
}

class Position extends Equatable {
  const Position(this.asset, this.quantity);

  final CryptoAsset asset;
  final Decimal quantity;

  @override
  List<Object?> get props => [asset, quantity];
}

class Quote extends Equatable {
  const Quote({
    required this.asset,
    required this.price,
    required this.updatedAt,
    this.change24h,
  });

  final CryptoAsset asset;
  final Decimal price;

  /// Variação percentual em 24 h.
  final Decimal? change24h;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [asset, price, change24h, updatedAt];
}

class PricePoint extends Equatable {
  const PricePoint(this.time, this.price);

  final DateTime time;
  final Decimal price;

  @override
  List<Object?> get props => [time, price];
}

/// Dado que pode vir do cache. [isStale]: a atualização falhou.
class Cached<T> extends Equatable {
  const Cached(this.value, {required this.fetchedAt, this.isStale = false});

  final T value;
  final DateTime fetchedAt;
  final bool isStale;

  @override
  List<Object?> get props => [value, fetchedAt, isStale];
}
