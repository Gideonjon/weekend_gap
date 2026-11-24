import 'package:flutter/material.dart';

String usd(double? v) {
  if (v == null) return '—';
  if (v >= 1000) return '\$${v.toStringAsFixed(0)}';
  if (v >= 1) return '\$${v.toStringAsFixed(2)}';
  return '\$${v.toStringAsFixed(4)}';
}

String compactUsd(double? v) {
  if (v == null) return '—';
  if (v >= 1e9) return '\$${(v / 1e9).toStringAsFixed(1)}B';
  if (v >= 1e6) return '\$${(v / 1e6).toStringAsFixed(1)}M';
  if (v >= 1e3) return '\$${(v / 1e3).toStringAsFixed(1)}K';
  return '\$${v.toStringAsFixed(0)}';
}

String pct(double? v) {
  if (v == null) return '—';
  final sign = v > 0 ? '+' : '';
  return '$sign${v.toStringAsFixed(2)}%';
}

String age(Duration? d) {
  if (d == null) return 'unknown';
  if (d.inMinutes < 1) return 'just now';
  if (d.inHours < 1) return '${d.inMinutes}m ago';
  if (d.inDays < 1) return '${d.inHours}h ago';
  return '${d.inDays}d ${d.inHours % 24}h ago';
}

Color gapColor(double? v) {
  if (v == null) return Colors.grey;
  if (v.abs() < 0.25) return Colors.blueGrey.shade300;
  return v > 0 ? const Color(0xFF27AD75) : const Color(0xFFF0616D);
}
