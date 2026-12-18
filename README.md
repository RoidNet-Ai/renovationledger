# Renovation Ledger: Budget & Payments

Track a home renovation: the budget, each stage payment, change orders, materials and what is still owed to each contractor. Offline, Arabic and English.

دفتر الترميم: الميزانية والدفعات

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
- Ads and purchases are wired but inert until their ids exist: an empty id means
  no ad is requested and billing stays unconfigured.
