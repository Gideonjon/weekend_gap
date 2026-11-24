import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/tokenized_stock.dart';

/// Read-only client for the public Coinbase Tokenized Stocks API (no key).
/// Docs: https://docs.base.org/sdks/tokenized-stocks/overview
class TokenizedStocksApi {
  static const _base = 'https://api.coinbase.com/v1/tokenized-stocks';
  final http.Client _client;

  TokenizedStocksApi([http.Client? client]) : _client = client ?? http.Client();

  Future<List<TokenizedStock>> listAll() async {
    final out = <TokenizedStock>[];
    String? pageToken;
    var guard = 0;
    do {
      final params = <String, String>{'page_size': '500'};
      if (pageToken != null) params['page_token'] = pageToken;
      final uri = Uri.parse(_base).replace(queryParameters: params);
      final res = await _client.get(uri).timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) {
        throw ApiException('Tokenized Stocks API returned ${res.statusCode}');
      }
      final body = jsonDecode(res.body);
      out.addAll(parseRecords(body)
          .map(TokenizedStock.fromJson)
          .where((s) => s.contractAddress.isNotEmpty));
      pageToken = body is Map ? body['next_page_token'] as String? : null;
      if (pageToken != null && pageToken.isEmpty) pageToken = null;
    } while (pageToken != null && ++guard < 20);
    return out;
  }

  /// The docs don't name the top-level array key, so accept a bare list or
  /// the first list-of-objects value in the response object.
  static List<Map<String, dynamic>> parseRecords(dynamic body) {
    List? raw;
    if (body is List) {
      raw = body;
    } else if (body is Map) {
      for (final v in body.values) {
        if (v is List && (v.isEmpty || v.first is Map)) {
          raw = v;
          break;
        }
      }
    }
    return (raw ?? const [])
        .whereType<Map>()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
  }
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}
