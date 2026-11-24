import '../util/parse.dart';

/// One record from GET https://api.coinbase.com/v1/tokenized-stocks
class TokenizedStock {
  final String contractAddress;
  final String symbol;
  final String name;
  final int decimals;

  /// Real scaling factor between token units and underlying shares
  /// (already divided by 1e18 if the API returned it WAD-scaled).
  final double? multiplier;

  /// Chainlink-based reference value per token. Not a tradable quote.
  final double? navPrice;
  final DateTime? navUpdatedAt;
  final String? iconUrl;
  final String? isin;

  const TokenizedStock({
    required this.contractAddress,
    required this.symbol,
    required this.name,
    required this.decimals,
    this.multiplier,
    this.navPrice,
    this.navUpdatedAt,
    this.iconUrl,
    this.isin,
  });

  factory TokenizedStock.fromJson(Map<String, dynamic> j) {
    final symbol = toStr(j['symbol']) ?? toStr(j['ticker']) ?? '?';
    var mult = toDouble(j['multiplier']);
    if (mult != null && mult > 1e9) mult = mult / 1e18; // WAD-scaled
    final nav = toDouble(j['nav_price']);
    return TokenizedStock(
      contractAddress: (toStr(j['contract_address']) ?? '').toLowerCase(),
      symbol: symbol,
      name: toStr(j['name']) ?? symbol,
      decimals: toInt(j['decimals']) ?? 18,
      multiplier: mult,
      // A zero/missing NAV is not a usable price.
      navPrice: (nav != null && nav > 0) ? nav : null,
      navUpdatedAt: toDateTime(j['nav_price_updated_at']),
      iconUrl: toStr(j['icon_url']),
      isin: toStr(j['isin']),
    );
  }

  String get fallbackIconUrl =>
      'https://api.coinbase.com/v1/tokenized-stocks/images/$symbol';

  Duration? navAge(DateTime nowUtc) =>
      navUpdatedAt == null ? null : nowUtc.difference(navUpdatedAt!);
}
