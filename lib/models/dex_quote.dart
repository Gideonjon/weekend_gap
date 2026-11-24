import '../util/parse.dart';

/// Best (deepest-liquidity) DEX pair price for a token, from DexScreener.
class DexQuote {
  final double priceUsd;
  final double liquidityUsd;
  final double? volume24hUsd;
  final String dexId;
  final String pairAddress;
  final String url;
  final String counterSymbol;

  const DexQuote({
    required this.priceUsd,
    required this.liquidityUsd,
    required this.dexId,
    required this.pairAddress,
    required this.url,
    required this.counterSymbol,
    this.volume24hUsd,
  });

  /// Builds a quote for [tokenAddress] (lowercase) from one DexScreener pair.
  /// Returns null if the pair doesn't involve the token or has no USD price.
  static DexQuote? fromPair(Map<String, dynamic> pair, String tokenAddress) {
    final base = (pair['baseToken'] as Map?) ?? const {};
    final quote = (pair['quoteToken'] as Map?) ?? const {};
    final baseAddr = (toStr(base['address']) ?? '').toLowerCase();
    final quoteAddr = (toStr(quote['address']) ?? '').toLowerCase();

    final basePriceUsd = toDouble(pair['priceUsd']);
    if (basePriceUsd == null || basePriceUsd <= 0) return null;

    double price;
    String counter;
    if (baseAddr == tokenAddress) {
      price = basePriceUsd;
      counter = toStr(quote['symbol']) ?? '?';
    } else if (quoteAddr == tokenAddress) {
      // priceNative = how many quote tokens one base token costs.
      final priceNative = toDouble(pair['priceNative']);
      if (priceNative == null || priceNative <= 0) return null;
      price = basePriceUsd / priceNative;
      counter = toStr(base['symbol']) ?? '?';
    } else {
      return null;
    }

    final liq = (pair['liquidity'] as Map?) ?? const {};
    final vol = (pair['volume'] as Map?) ?? const {};
    return DexQuote(
      priceUsd: price,
      liquidityUsd: toDouble(liq['usd']) ?? 0,
      volume24hUsd: toDouble(vol['h24']),
      dexId: toStr(pair['dexId']) ?? 'dex',
      pairAddress: toStr(pair['pairAddress']) ?? '',
      url: toStr(pair['url']) ?? '',
      counterSymbol: counter,
    );
  }
}
