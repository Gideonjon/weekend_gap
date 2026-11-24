import 'dex_quote.dart';
import 'tokenized_stock.dart';

/// Pools thinner than this are flagged; their prices are easy to push around.
const double kMinTrustedLiquidityUsd = 10000;

class StockGap {
  final TokenizedStock stock;
  final DexQuote? dex;

  const StockGap(this.stock, this.dex);

  /// (DEX price − reference price) / reference price, as a percentage.
  /// Positive = DEX trades at a premium to the frozen oracle.
  double? get gapPct {
    final nav = stock.navPrice;
    final d = dex?.priceUsd;
    if (nav == null || d == null || nav <= 0) return null;
    return (d - nav) / nav * 100;
  }

  bool get hasPair => dex != null;
  bool get isThin => dex != null && dex!.liquidityUsd < kMinTrustedLiquidityUsd;

  /// Gaps sorted largest absolute first; rows without a gap go last.
  static List<StockGap> sorted(Iterable<StockGap> items) {
    final list = items.toList();
    list.sort((a, b) {
      final ga = a.gapPct, gb = b.gapPct;
      if (ga == null && gb == null) return a.stock.symbol.compareTo(b.stock.symbol);
      if (ga == null) return 1;
      if (gb == null) return -1;
      return gb.abs().compareTo(ga.abs());
    });
    return list;
  }
}
