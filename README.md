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
- Ads and purchases are wired but inert until their ids exist: an empty id means
  no ad is requested and billing stays unconfigured.
