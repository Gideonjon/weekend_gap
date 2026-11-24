/// US equity session awareness (NYSE/Nasdaq regular hours, America/New_York).
/// Full-day NYSE holidays are listed below; early closes are not modelled.
enum MarketSession { open, preMarket, afterHours, overnight, weekend, holiday }

class MarketHours {
  /// NYSE full-day closures (Eastern dates). Extend as needed.
  static final Set<String> holidays = {
    '2026-11-26', // Thanksgiving
    '2026-12-25', // Christmas
    '2027-01-01', // New Year's Day
    '2027-01-18', // MLK Day
    '2027-02-15', // Presidents' Day
  };

  static String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Eastern wall-clock time, returned inside a UTC DateTime container.
  static DateTime toEastern(DateTime instant) {
    final u = instant.toUtc();
    return u.add(Duration(hours: isUsDst(u) ? -4 : -5));
  }

  /// US DST: 2nd Sunday of March 02:00 EST (07:00 UTC) to
  /// 1st Sunday of November 02:00 EDT (06:00 UTC).
  static bool isUsDst(DateTime utc) {
    final u = utc.toUtc();
    final start = _nthSunday(u.year, 3, 2).add(const Duration(hours: 7));
    final end = _nthSunday(u.year, 11, 1).add(const Duration(hours: 6));
    return !u.isBefore(start) && u.isBefore(end);
  }

  static DateTime _nthSunday(int year, int month, int n) {
    final first = DateTime.utc(year, month, 1);
    final toSunday = (DateTime.sunday - first.weekday) % 7;
    return first.add(Duration(days: toSunday + 7 * (n - 1)));
  }

  static MarketSession sessionAt(DateTime instant) {
    final e = toEastern(instant);
    if (e.weekday == DateTime.saturday || e.weekday == DateTime.sunday) {
      return MarketSession.weekend;
    }
    if (holidays.contains(_ymd(e))) return MarketSession.holiday;
    final m = e.hour * 60 + e.minute;
    if (m < 4 * 60) return MarketSession.overnight;
    if (m < 9 * 60 + 30) return MarketSession.preMarket;
    if (m < 16 * 60) return MarketSession.open;
    if (m < 20 * 60) return MarketSession.afterHours;
    return MarketSession.overnight;
  }

  static String label(MarketSession s) => switch (s) {
        MarketSession.open => 'US market OPEN',
        MarketSession.preMarket => 'Pre-market',
        MarketSession.afterHours => 'After hours',
        MarketSession.overnight => 'US market closed (overnight)',
        MarketSession.weekend => 'Weekend — US market closed',
        MarketSession.holiday => 'US market holiday — closed',
      };

  static String explainer(MarketSession s) => s == MarketSession.open
      ? 'The oracle is tracking the live stock price. Gaps should be small; '
          'big ones mean thin liquidity or a dislocated pool.'
      : 'The Chainlink reference is holding its last value, but DEX pools '
          'keep trading 24/7. The gap is the market\'s bet on the next open.';
}
