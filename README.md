# Weekend Gap



Coinbase tokenized stocks on Base trade on DEX pools around the clock, but
their Chainlink reference price stops moving when US markets close. Weekend Gap
shows the gap between the two for every token, live: how much the onchain
market is paying above or below the last official price while Wall Street is
closed.

- Pulls every token from the public **Tokenized Stocks API** (no key)
- Finds the deepest Base DEX pool for each token via **DexScreener** (no key)
- Gap = (DEX price − Chainlink reference) ÷ reference
- Knows US market hours (Eastern time, DST, NYSE holidays)
- Flags pools with thin liquidity (< $10K) so a fake gap doesn't fool you
- One tap to **post a gap on X** with #Stocksmaxxing @buildonbase

## Run it

Requires Flutter 3.27+ (Dart 3.6+).

```bash
cd weekend_gap
flutter create . --project-name weekend_gap --platforms=android,ios
flutter pub get
flutter test
flutter run
```

`flutter create .` only adds the missing platform folders (android/, ios/).
It keeps the existing `lib/`, `test/` and `pubspec.yaml`.

### Android: two manifest edits (required)

In `android/app/src/main/AndroidManifest.xml`:

1. Add internet access above `<application>` (release builds need it):
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   ```
2. Let `url_launcher` open links (Android 11+). Add this inside `<manifest>`:
   ```xml
   <queries>
     <intent>
       <action android:name="android.intent.action.VIEW"/>
       <data android:scheme="https"/>
     </intent>
   </queries>
   ```

### Why not web?

Browsers may block the Coinbase API with CORS. Run on an Android phone or
emulator, iOS, or desktop instead.

## First thing to verify

The docs don't publish a sample response for the Tokenized Stocks API, so
the parser is defensive: it accepts a bare list or any top-level list key, and
numbers as strings or numbers. Run once and check:

```bash
curl -s "https://api.coinbase.com/v1/tokenized-stocks?page_size=2" | head -c 1500
curl -s "https://api.dexscreener.com/tokens/v1/base/<a_contract_address>" | head -c 1500
```

If a field name differs (for example `nav_price` is nested), fix it in
`lib/models/tokenized_stock.dart`.

## Code map

```
lib/
  main.dart                       theme (Base blue, dark)
  models/tokenized_stock.dart     API record + defensive parsing
  models/dex_quote.dart           best DEX pool price (base or quote side)
  models/stock_gap.dart           gap math, thin-liquidity flag, sorting
  services/tokenized_stocks_api.dart  paginated API client
  services/dex_prices.dart        DexScreener batches of 30
  services/market_hours.dart      ET conversion, DST, sessions, holidays
  services/gap_repository.dart    joins the two sources
  screens/home_screen.dart        session banner, extremes, gap list
  screens/detail_screen.dart      prices, pool info, Post on X, links
test/                             market hours + parsing/gap math
```



## Disclaimer

The reference price is a Chainlink NAV value, not a tradable quote.
Informational only, not financial advice. Coinbase tokenized stocks are
available only to eligible persons outside the US.
