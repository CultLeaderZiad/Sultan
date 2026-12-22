# سلطان · Sultan

![Dart](https://img.shields.io/badge/Dart-3.14-00B4AB?logo=dart&logoColor=white)
![Flutter](https://img.shields.io/badge/Flutter-3.50-00B4AB?logo=flutter&logoColor=white)
![CI](https://github.com/CultLeaderZiad/SULTAN-App/actions/workflows/ci.yml/badge.svg?branch=main)

An Arabic-first money app for young Muslims, written entirely in Dart with Flutter and Firebase.
It answers one question every day: how much can I still spend?

![Welcome, home, goals and zakat, in Arabic](docs/arabic-light.jpg)
![Gam'iya, investments, reports and budgets, in English, dark](docs/english-dark.jpg)

## What it does

- **Daily allowance** from the month's income, budgets and remaining days, with one star per day.
- **Budgets, goals and gam'iyas** (rotating savings circles), including your turn and next payment.
- **Zakat** on cash, gold, silver and debts, with the nisab at live prices and the lunar year (hawl).
- **Purification** of income you mark as doubtful.
- **Gold and investments**, valued at the current metal price.
- **Reports**, CSV export, a sourced halal guide and prayer times worked out on the device.
- **Account**: optional. Guests stay on the device; signing in uploads their records and syncs them.
- **Community** and an **AI advisor** (Gemini), both for signed-in users.

Arabic and English, light and dark.

## Run it

```bash
flutter pub get
flutter run
```

Without keys, everything except the account, community and advisor works.

## Connect Firebase

1. Create a Firebase project and add your Android, iOS or web apps (`com.cultleaderziad.sultan`).
2. Enable Authentication (Email/Password, Google), Firestore and AI Logic (Gemini Developer API).
3. Copy `.env.example` to `.env` and fill it in.
4. For Google sign-in on Android, add your signing key's SHA-1 in the project settings.
5. Deploy the rules, then run:

```bash
firebase deploy --only firestore
```

```bash
flutter run --dart-define-from-file=.env
```

Turn on App Check before publishing. Moderators need a `moderator: true` custom claim, set with the Admin SDK.

## How it is built

| Folder | Holds |
| --- | --- |
| `lib/core` | Money as whole thousandths, dates, formatting, the khatam star, shared widgets |
| `lib/data` | The `Store` interface, the on-device database (drift) and the pure `Ledger` calculations |
| `lib/cloud` | The Firestore `Store`, sign-in, sync and community |
| `lib/features` | One folder per screen |

Screens only know `Store`, so guests and signed-in users share the same code. `firestore.rules` limits records to their owner and checks every field.

## Test

```bash
flutter test
```

The security rules run against the emulator (Java 21):

```bash
npx firebase-tools@14 emulators:exec --only firestore --project demo-sultan "flutter test test_rules"
```

## Limits

- The halal guide is a general introduction, not a fatwa, and needs review by a scholar before release.
- Metal prices are world spot prices, without local markup.
- Release builds are signed with debug keys. Add your own before publishing.
