import '../models/stock_gap.dart';
import 'dex_prices.dart';
import 'tokenized_stocks_api.dart';

class GapRepository {
  final TokenizedStocksApi stocksApi;
  final DexPrices dexPrices;

  GapRepository({TokenizedStocksApi? stocksApi, DexPrices? dexPrices})
      : stocksApi = stocksApi ?? TokenizedStocksApi(),
        dexPrices = dexPrices ?? DexPrices();

  Future<List<StockGap>> load() async {
    final stocks = await stocksApi.listAll();
    final quotes =
        await dexPrices.quotes(stocks.map((s) => s.contractAddress).toList());
    return StockGap.sorted(
        stocks.map((s) => StockGap(s, quotes[s.contractAddress])));
  }
}
