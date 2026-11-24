import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/dex_quote.dart';

/// DEX prices on Base via DexScreener's free public API (no key, ~300 req/min).
/// GET https://api.dexscreener.com/tokens/v1/base/{addr1,addr2,...} (≤30)
class DexPrices {
  static const _base = 'https://api.dexscreener.com/tokens/v1/base';
  static const _batch = 30;
  final http.Client _client;

  DexPrices([http.Client? client]) : _client = client ?? http.Client();

  /// Returns the deepest-liquidity quote per lowercase token address.
  Future<Map<String, DexQuote>> quotes(List<String> addresses) async {
    final wanted = addresses.map((a) => a.toLowerCase()).toSet().toList();
    final best = <String, DexQuote>{};
    for (var i = 0; i < wanted.length; i += _batch) {
      final chunk = wanted.sublist(
          i, i + _batch > wanted.length ? wanted.length : i + _batch);
      final uri = Uri.parse('$_base/${chunk.join(',')}');
      final res = await _client.get(uri).timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) continue; // partial data beats none
      final body = jsonDecode(res.body);
      final pairs = body is List
          ? body
          : (body is Map && body['pairs'] is List ? body['pairs'] as List : const []);
      pickBest(pairs, chunk, best);
    }
    return best;
  }

  /// Exposed for tests: folds pairs into [best], keeping max liquidity.
  static void pickBest(
      List pairs, List<String> tokens, Map<String, DexQuote> best) {
    for (final p in pairs.whereType<Map>()) {
      final pair = Map<String, dynamic>.from(p);
      if (pair['chainId'] != null && pair['chainId'] != 'base') continue;
      for (final t in tokens) {
        final q = DexQuote.fromPair(pair, t);
        if (q == null) continue;
        final cur = best[t];
        if (cur == null || q.liquidityUsd > cur.liquidityUsd) best[t] = q;
      }
    }
  }
}
