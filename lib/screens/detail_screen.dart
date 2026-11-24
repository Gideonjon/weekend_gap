import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/stock_gap.dart';
import '../services/market_hours.dart';
import '../util/format.dart';
import '../widgets/stock_icon.dart';

class DetailScreen extends StatelessWidget {
  final StockGap gap;
  const DetailScreen({super.key, required this.gap});

  String _shareText() {
    final s = gap.stock;
    final g = gap.gapPct;
    final session = MarketHours.sessionAt(DateTime.now());
    final direction = g == null
        ? 'is trading onchain'
        : g >= 0
            ? 'is trading ${g.abs().toStringAsFixed(2)}% ABOVE'
            : 'is trading ${g.abs().toStringAsFixed(2)}% BELOW';
    final when = session == MarketSession.open
        ? 'during market hours'
        : 'while US markets are closed';
    return '\$${s.symbol} on Base $direction its Chainlink reference price '
        '$when.\n\nTracked with Weekend Gap, built for #Stocksmaxxing '
        '@buildonbase';
  }

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final s = gap.stock;
    final d = gap.dex;
    final g = gap.gapPct;
    final now = DateTime.now().toUtc();

    Widget row(String k, String v) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(children: [
            Text(k, style: Theme.of(context).textTheme.bodyMedium),
            const Spacer(),
            Flexible(
              child: Text(v,
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ]),
        );

    return Scaffold(
      appBar: AppBar(title: Text(s.symbol), backgroundColor: Colors.transparent),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(children: [
            StockIcon(s, size: 56),
            const SizedBox(width: 14),
            Expanded(
              child: Text(s.name,
                  style: Theme.of(context).textTheme.titleMedium),
            ),
          ]),
          const SizedBox(height: 24),
          Center(
            child: Text(pct(g),
                style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w800,
                    color: gapColor(g))),
          ),
          Center(
            child: Text(
              g == null
                  ? 'Gap unavailable'
                  : g >= 0
                      ? 'DEX premium to reference'
                      : 'DEX discount to reference',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(children: [
                row('DEX price', usd(d?.priceUsd)),
                row('Chainlink reference', usd(s.navPrice)),
                row('Reference updated', age(s.navAge(now))),
                row('Multiplier',
                    s.multiplier == null ? '—' : s.multiplier!.toStringAsFixed(6)),
                const Divider(),
                row('Best pool',
                    d == null ? 'None found' : '${d.dexId} · vs ${d.counterSymbol}'),
                row('Pool liquidity', compactUsd(d?.liquidityUsd)),
                row('24h volume', compactUsd(d?.volume24hUsd)),
              ]),
            ),
          ),
          if (gap.isThin)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'This pool is thin, so a single trade can move the price. '
                'Treat the gap with caution.',
                style: TextStyle(color: Colors.amber),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            icon: const Icon(Icons.campaign),
            label: const Text('Post this gap on X'),
            onPressed: () => _open(Uri(
              scheme: 'https',
              host: 'x.com',
              path: '/intent/post',
              queryParameters: {'text': _shareText()},
            ).toString()),
          ),
          const SizedBox(height: 8),
          if (d != null && d.url.isNotEmpty)
            OutlinedButton.icon(
              icon: const Icon(Icons.candlestick_chart),
              label: const Text('Open pool chart'),
              onPressed: () => _open(d.url),
            ),
          OutlinedButton.icon(
            icon: const Icon(Icons.receipt_long),
            label: const Text('View token on Basescan'),
            onPressed: () =>
                _open('https://basescan.org/token/${s.contractAddress}'),
          ),
          const SizedBox(height: 24),
          Text(
            'The reference price is a Chainlink NAV value, not a tradable '
            'quote, and it holds its last value outside US market hours. '
            'Informational only — not financial advice.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
