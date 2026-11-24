import 'package:flutter_test/flutter_test.dart';
import 'package:weekend_gap/services/market_hours.dart';

void main() {
  group('US DST', () {
    test('2026 DST starts Mar 8 07:00 UTC, ends Nov 1 06:00 UTC', () {
      expect(MarketHours.isUsDst(DateTime.utc(2026, 3, 8, 6, 59)), isFalse);
      expect(MarketHours.isUsDst(DateTime.utc(2026, 3, 8, 7, 0)), isTrue);
      expect(MarketHours.isUsDst(DateTime.utc(2026, 11, 1, 5, 59)), isTrue);
      expect(MarketHours.isUsDst(DateTime.utc(2026, 11, 1, 6, 0)), isFalse);
    });
  });

  group('sessions', () {
    // Tue 24 Nov 2026 is EST (UTC-5).
    test('regular hours', () {
      expect(MarketHours.sessionAt(DateTime.utc(2026, 11, 24, 14, 30)),
          MarketSession.open); // 09:30 ET
      expect(MarketHours.sessionAt(DateTime.utc(2026, 11, 24, 20, 59)),
          MarketSession.open); // 15:59 ET
      expect(MarketHours.sessionAt(DateTime.utc(2026, 11, 24, 21, 0)),
          MarketSession.afterHours); // 16:00 ET
    });

    test('pre-market and overnight', () {
      expect(MarketHours.sessionAt(DateTime.utc(2026, 11, 24, 14, 29)),
          MarketSession.preMarket);
      expect(MarketHours.sessionAt(DateTime.utc(2026, 11, 24, 8, 0)),
          MarketSession.overnight); // 03:00 ET
    });

    test('weekend uses Eastern date, not UTC date', () {
      // Sat 28 Nov 03:00 UTC = Fri 27 Nov 22:00 ET -> overnight, not weekend.
      expect(MarketHours.sessionAt(DateTime.utc(2026, 11, 28, 3, 0)),
          MarketSession.overnight);
      expect(MarketHours.sessionAt(DateTime.utc(2026, 11, 28, 15, 0)),
          MarketSession.weekend);
      // Mon 30 Nov 04:00 UTC = Sun 23:00 ET -> still weekend.
      expect(MarketHours.sessionAt(DateTime.utc(2026, 11, 30, 4, 0)),
          MarketSession.weekend);
    });

    test('summer offset is UTC-4', () {
      // Wed 15 Jul 2026 13:30 UTC = 09:30 EDT.
      expect(MarketHours.sessionAt(DateTime.utc(2026, 7, 15, 13, 30)),
          MarketSession.open);
    });
  });

  test('Thanksgiving is a holiday, Friday after is not', () {
    expect(MarketHours.sessionAt(DateTime.utc(2026, 11, 26, 16, 0)),
        MarketSession.holiday);
    expect(MarketHours.sessionAt(DateTime.utc(2026, 11, 27, 16, 0)),
        MarketSession.open);
  });
}
