import 'dart:async';

import 'package:flutter/material.dart';

import '../models/stock_gap.dart';
import '../services/gap_repository.dart';
import '../services/market_hours.dart';
import '../util/format.dart';
import '../widgets/stock_icon.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repo = GapRepository();
  List<StockGap> _gaps = const [];
  bool _loading = true;
  String? _error;
  DateTime? _lastUpdated;
  bool _hideUnpriced = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 60), (_) => _refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final gaps = await _repo.load();
      if (!mounted) return;
      setState(() {
        _gaps = gaps;
        _error = null;
        _loading = false;
        _lastUpdated = DateTime.now();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = MarketHours.sessionAt(DateTime.now());
    final visible =
        _hideUnpriced ? _gaps.where((g) => g.gapPct != null).toList() : _gaps;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekend Gap',
            style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: _hideUnpriced ? 'Show all tokens' : 'Hide tokens without a gap',
            icon: Icon(_hideUnpriced ? Icons.filter_alt : Icons.filter_alt_off),
            onPressed: () => setState(() => _hideUnpriced = !_hideUnpriced),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            _SessionCard(session: session),
            const SizedBox(height: 12),
            if (_gaps.isNotEmpty) _Extremes(gaps: _gaps),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (_error != null && _gaps.isEmpty)
              _ErrorCard(message: _error!, onRetry: _refresh),
            if (!_loading && _error == null && visible.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Text('No tokens with both a DEX price and a reference '
                    'price yet. Tap the filter to see all tokens.'),
              ),
            ...visible.map((g) => _GapTile(gap: g)),
            if (_lastUpdated != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(
                  'Updated ${TimeOfDay.fromDateTime(_lastUpdated!).format(context)} · '
                  'refreshes every 60s · reference data, not financial advice',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  final MarketSession session;
  const _SessionCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final open = session == MarketSession.open;
    final et = MarketHours.toEastern(DateTime.now());
    final hh = et.hour.toString().padLeft(2, '0');
    final mm = et.minute.toString().padLeft(2, '0');
    return Card(
      color: open ? const Color(0xFF12301F) : const Color(0xFF14204A),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(open ? Icons.circle : Icons.nightlight_round,
                  size: 14, color: open ? Colors.greenAccent : Colors.amber),
              const SizedBox(width: 8),
              Text(MarketHours.label(session),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const Spacer(),
              Text('$hh:$mm ET',
                  style: Theme.of(context).textTheme.bodySmall),
            ]),
            const SizedBox(height: 8),
            Text(MarketHours.explainer(session),
                style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _Extremes extends StatelessWidget {
  final List<StockGap> gaps;
  const _Extremes({required this.gaps});

  @override
  Widget build(BuildContext context) {
    final priced = gaps.where((g) => g.gapPct != null && !g.isThin).toList();
    if (priced.isEmpty) return const SizedBox.shrink();
    priced.sort((a, b) => b.gapPct!.compareTo(a.gapPct!));
    final top = priced.first, bottom = priced.last;
    Widget box(String title, StockGap g) => Expanded(
          child: Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => DetailScreen(gap: g))),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.labelSmall),
                    const SizedBox(height: 6),
                    Text(g.stock.symbol,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700)),
                    Text(pct(g.gapPct),
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: gapColor(g.gapPct))),
                  ],
                ),
              ),
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        box('BIGGEST PREMIUM', top),
        const SizedBox(width: 8),
        box('BIGGEST DISCOUNT', bottom),
      ]),
    );
  }
}

class _GapTile extends StatelessWidget {
  final StockGap gap;
  const _GapTile({required this.gap});

  @override
  Widget build(BuildContext context) {
    final g = gap.gapPct;
    final s = gap.stock;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => DetailScreen(gap: gap))),
        leading: StockIcon(s),
        title: Row(children: [
          Text(s.symbol, style: const TextStyle(fontWeight: FontWeight.w700)),
          if (gap.isThin) ...[
            const SizedBox(width: 6),
            const Tooltip(
              message: 'Thin liquidity — price is easy to move',
              child: Icon(Icons.warning_amber_rounded,
                  size: 16, color: Colors.amber),
            ),
          ],
        ]),
        subtitle: Text(
          gap.hasPair
              ? 'DEX ${usd(gap.dex!.priceUsd)} · Ref ${usd(s.navPrice)}'
              : 'No DEX pair found · Ref ${usd(s.navPrice)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: gapColor(g).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(pct(g),
              style: TextStyle(
                  color: gapColor(g), fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorCard({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Text('Couldn\'t load prices: $message'),
            const SizedBox(height: 8),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ]),
        ),
      );
}
