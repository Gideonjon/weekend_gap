import 'package:flutter/material.dart';

import '../models/tokenized_stock.dart';

class StockIcon extends StatelessWidget {
  final TokenizedStock stock;
  final double size;
  const StockIcon(this.stock, {super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final letter = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
        shape: BoxShape.circle,
      ),
      child: Text(
        stock.symbol.isEmpty ? '?' : stock.symbol[0],
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: size * 0.4),
      ),
    );
    return ClipOval(
      child: Image.network(
        stock.iconUrl ?? stock.fallbackIconUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => letter,
      ),
    );
  }
}
