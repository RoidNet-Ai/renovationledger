# Renovation Budget Ledger

The money side of a renovation, kept where you can check it: the original scope, every approved change order, each stage payment, what is committed, what is still pending, and what is still owed to each contractor. Works offline, in Arabic and English. The change order is the point: an unapproved price never enters the total.

دفتر ميزانية الترميم

## What it is

Renovations go wrong in the money, not the tiles. This keeps the budget, every payment by stage, every change order and every invoice in one ledger, so you always know what you have spent, what is left, and what you still owe before the next trade arrives.

## Build

```
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

## Store identity

- Package: `com.roidnet.renovationledger`
- Repo: `renovationledger`
- Version 1.1.0+2. One question per page in every wizard; committed
  money is payments plus approved change orders only, everywhere.
- AdMob Android+iOS records exist under the exact name
  `renovationledger` with five units each (verified 2026-12-30),
  unlinked until store publication. `.github/workflows/admob_pin.yml`
  fetches the real ids by exact name and pins the ADMOB_* repo secrets
  the shared release workflow injects; release builds fail clearly if
  the real app id is missing. Test ids exist only in non-release
  proof builds.
- Products: pro_monthly 7.99, pro_yearly 39.99 with 7-day trial,
  pro_yearly_discount 27.99, pro_lifetime 59.99,
  pro_lifetime_discount 44.99. Free: 1 project, 50 entries.
