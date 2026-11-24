/// Defensive JSON helpers. The Tokenized Stocks API omits fields that hold
/// default values, and numbers may arrive as strings, so never assume shape.

double? toDouble(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v.trim());
  if (v is Map) {
    for (final k in const ['value', 'amount', 'price', 'usd']) {
      final d = toDouble(v[k]);
      if (d != null) return d;
    }
  }
  return null;
}

int? toInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v.trim());
  return null;
}

DateTime? toDateTime(dynamic v) {
  if (v == null) return null;
  if (v is String) {
    if (v.isEmpty) return null;
    final dt = DateTime.tryParse(v);
    if (dt != null) return dt.toUtc();
    final n = int.tryParse(v);
    return n == null ? null : _fromEpoch(n);
  }
  if (v is num) return _fromEpoch(v.toInt());
  if (v is Map) return toDateTime(v['seconds']);
  return null;
}

DateTime? _fromEpoch(int n) {
  if (n <= 0) return null; // unset timestamp
  // Treat large values as milliseconds.
  final ms = n > 100000000000 ? n : n * 1000;
  return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
}

String? toStr(dynamic v) {
  if (v == null) return null;
  final s = v.toString().trim();
  return s.isEmpty ? null : s;
}
