import 'package:flutter_test/flutter_test.dart';
import 'package:weekend_gap/models/dex_quote.dart';
import 'package:weekend_gap/models/stock_gap.dart';
import 'package:weekend_gap/models/tokenized_stock.dart';
import 'package:weekend_gap/services/dex_prices.dart';
import 'package:weekend_gap/services/tokenized_stocks_api.dart';

const nvda = '0x00000000000000000000000000000000000000aa';
const usdc = '0x833589fcd6edb6e08f4c7c32d4f71b54bda02913';

void main() {
  group('TokenizedStock.fromJson', () {
    test('parses string numbers, lowercases address, unscales WAD multiplier', () {
      final s = TokenizedStock.fromJson({
        'contract_address': '0x00000000000000000000000000000000000000AA',
        'symbol': 'NVDA',
        'name': 'NVIDIA',
        'decimals': 18,
        'multiplier': '1002000000000000000',
        'nav_price': '182.50',
        'nav_price_updated_at': '2026-11-20T21:00:00Z',
      });
      expect(s.contractAddress, nvda);
      expect(s.multiplier, closeTo(1.002, 1e-9));
      expect(s.navPrice, 182.5);
      expect(s.navUpdatedAt, DateTime.utc(2026, 11, 20, 21));
    });

    test('missing or zero NAV is not a usable price', () {
      final s = TokenizedStock.fromJson(
          {'contract_address': nvda, 'symbol': 'X', 'nav_price': 0});
      expect(s.navPrice, isNull);
      expect(s.multiplier, isNull);
    });

    test('record list found under any top-level key', () {
      expect(
          TokenizedStocksApi.parseRecords({
            'tokenized_stocks': [
              {'symbol': 'A'}
            ],
            'next_page_token': 'x'
          }).length,
          1);
      expect(TokenizedStocksApi.parseRecords([{'symbol': 'A'}]).length, 1);
    });
  });

  group('DexQuote', () {
    test('token as base uses priceUsd', () {
      final q = DexQuote.fromPair({
        'baseToken': {'address': nvda, 'symbol': 'NVDA'},
        'quoteToken': {'address': usdc, 'symbol': 'USDC'},
        'priceUsd': '185.00',
        'priceNative': '185.00',
        'liquidity': {'usd': 50000},
      }, nvda)!;
      expect(q.priceUsd, 185);
      expect(q.counterSymbol, 'USDC');
    });

    test('token as quote derives price from priceUsd / priceNative', () {
      // 1 WETH = 20 NVDA tokens, WETH = $3700 -> NVDA = $185
      final q = DexQuote.fromPair({
        'baseToken': {'address': '0xweth', 'symbol': 'WETH'},
        'quoteToken': {'address': nvda, 'symbol': 'NVDA'},
        'priceUsd': '3700',
        'priceNative': '20',
      }, nvda)!;
      expect(q.priceUsd, closeTo(185, 1e-9));
    });

    test('pickBest keeps deepest pool', () {
      final best = <String, DexQuote>{};
      DexPrices.pickBest([
        {
          'chainId': 'base',
          'baseToken': {'address': nvda},
          'quoteToken': {'address': usdc},
          'priceUsd': '190',
          'liquidity': {'usd': 500},
        },
        {
          'chainId': 'base',
          'baseToken': {'address': nvda},
          'quoteToken': {'address': usdc},
          'priceUsd': '185',
          'liquidity': {'usd': 90000},
        },
      ], [nvda], best);
      expect(best[nvda]!.priceUsd, 185);
    });
  });

  group('StockGap', () {
    TokenizedStock stock(String sym, double? nav) => TokenizedStock(
        contractAddress: sym, symbol: sym, name: sym, decimals: 18, navPrice: nav);
    DexQuote quote(double p) => DexQuote(
        priceUsd: p,
        liquidityUsd: 1e5,
        dexId: 'aerodrome',
        pairAddress: '',
        url: '',
        counterSymbol: 'USDC');

    test('gap is premium-positive', () {
      expect(StockGap(stock('A', 100), quote(102)).gapPct, closeTo(2, 1e-9));
      expect(StockGap(stock('A', 100), quote(97)).gapPct, closeTo(-3, 1e-9));
      expect(StockGap(stock('A', null), quote(97)).gapPct, isNull);
    });

    test('sorted by absolute gap, unpriced last', () {
      final out = StockGap.sorted([
        StockGap(stock('SMALL', 100), quote(100.5)),
        StockGap(stock('NONE', 100), null),
        StockGap(stock('BIGNEG', 100), quote(95)),
      ]);
      expect(out.map((g) => g.stock.symbol), ['BIGNEG', 'SMALL', 'NONE']);
    });
  });
}
