<div align="center">

<img src="assets/images/app_icon.png" width="96" alt="Basket Run app icon">

# Basket Run

**A modern grocery-only delivery app with scheduled 2-hour delivery slots, barcode scanning, offline-first basket, reusable lists, and an interactive Support Bot.**

![Flutter](https://img.shields.io/badge/Flutter-stable-02569B?logo=flutter&logoColor=white)
![Architecture](https://img.shields.io/badge/Clean%20Architecture-BLoC-15803D)
![Platforms](https://img.shields.io/badge/platform-iOS%20%7C%20Android-1B5E20)
![Tests](https://img.shields.io/badge/tests-60%20passing-brightgreen)
![License: MIT](https://img.shields.io/badge/license-MIT-green)

</div>

## Screenshots

| Shop (Light) | Shop (Dark) | Product Details | Barcode Scanner |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/shop_light.png" width="200"> | <img src="docs/screenshots/shop_dark.png" width="200"> | <img src="docs/screenshots/product_detail.png" width="200"> | <img src="docs/screenshots/barcode_scanner.png" width="200"> |

| Offline Basket | Delivery Slots | Order Tracking | Support Bot |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/basket.png" width="200"> | <img src="docs/screenshots/slot_picker.png" width="200"> | <img src="docs/screenshots/order_tracking.png" width="200"> | <img src="docs/screenshots/support_bot.png" width="200"> |

## Features

**Shopping & Barcode Scanning**
- Browse 8 grocery categories and curated Fresh Picks with live stock status badges (`In Stock`, `Low Stock`, `Out of Stock`).
- Product detail pages with unit/weight variant selectors (`250g`, `500g`, `1 kg`), stock-clamped quantity steppers, and per-item substitution rules.
- Instant search with filter chips (`In Stock`, `Organic`, `Under $5`) and a dedicated Barcode Scanner with quick sample lookup and matched product cards.

**Scheduled Delivery Slots & Checkout**
- Rolling 5-day delivery slot picker with 2-hour windows, cutoff enforcement, limited-slot indicators, peak pricing, and free-delivery windows.
- Offline-first SQLite basket with live tab badge, free-delivery progress bar (`$35.00` threshold), `$15.00` minimum order validation, and per-item substitution preferences.
- Two-step checkout with saved delivery address, slot summary, saved payment methods, and transactional order placement.

**Reusable Lists & One-Tap Reorder**
- Create and manage reusable grocery lists (e.g., *Weekly Essentials*, *Sunday Brunch*) with per-item substitution preferences (`Similar brand`, `Same item only (Refund)`, `Call me first`).
- Add an entire shopping list or reorder any past delivery into your basket in one tap.

**Order Tracking & Basket Buddy Support Bot**
- Live 5-step vertical order timeline (`Placed` → `Confirmed` → `Packing` → `Out for Delivery` → `Delivered`) with shopper notes and interactive status progression.
- Built-in **Basket Buddy** Support Bot with context-aware quick replies, inline order status cards, slot-reschedule shortcuts, instant wallet credit resolution, and specialist ticket escalation.

**Onboarding, Auth & Personalization**
- 3-slide onboarding flow, Phone OTP sign-in (or Guest access), and full Address Book CRUD with default delivery address selection.
- Material 3 **Light**, **Dark**, and **System** theme switching, profile editing, and polished floating feedback snackbars.

## Local-First Architecture

Everything runs cleanly on-device with zero external backend setup required:
- **SQLite (`sqflite`)** stores the product catalog, variants, addresses, offline basket, shopping lists, orders, and support chat history with versioned schema migrations (`v1 → v2`) and reactive table notifications (`DbChangeNotifier`).
- **`flutter_secure_storage`** holds session tokens; **`shared_preferences`** stores non-sensitive flags (theme mode, onboarding state, notification preference).
- All monetary values are stored and calculated in **integer minor units (cents)** to prevent floating-point rounding bugs.

## Tech Stack & Folder Structure

- **Framework:** Flutter (Dart 3 sealed classes, pattern matching, records)
- **Architecture:** Feature-first Clean Architecture (`presentation → domain ← data`)
- **State Management:** `flutter_bloc` + `bloc_concurrency` (`restartable`, `droppable`, `sequential`)
- **Navigation & DI:** `go_router` (`StatefulShellRoute.indexedStack` + auth/onboarding redirect) · `get_it`
- **Storage:** `sqflite`, `flutter_secure_storage`, `shared_preferences`
- **Testing:** `flutter_test`, `bloc_test`, `mocktail`, `sqflite_common_ffi` (60 unit, repository, datasource, bloc, and widget tests)

```
lib/
├── main.dart / bootstrap.dart / app.dart
├── l10n/                  ARB localization (app_en.arb)
├── core/
│   ├── constants/         app_constants.dart, db_tables.dart
│   ├── database/          app_database.dart, migrations.dart, seed_data.dart, db_change_notifier.dart
│   ├── di/                injection.dart (get_it)
│   ├── error/             exceptions.dart, failures.dart, result.dart, guard.dart
│   ├── router/            app_router.dart, routes.dart
│   ├── storage/           secure_storage_service.dart, preferences_service.dart
│   ├── theme/             app_colors.dart, app_spacing.dart, app_theme.dart, theme_cubit.dart
│   ├── usecase/           usecase.dart
│   ├── utils/             clock.dart, app_logger.dart, validators.dart, currency_formatter.dart
│   └── widgets/           AppButton, AppTextField, AppSnackBar, LoadingView, EmptyView, ErrorView, ConfirmDialog
└── features/
    ├── auth/              onboarding, phone OTP login, address book
    ├── shopping/          category grid, search, product details, barcode scanner, StockPolicy
    ├── checkout/          offline SQLite basket, CartPricingCalculator, DeliverySlotService, checkout
    ├── lists/             reusable shopping lists & per-item substitution preferences
    ├── tracking/          5-step order tracking, order history & one-tap reorder
    ├── support/           Support Hub, Basket Buddy chat & SupportBotEngine
    └── profile/           profile editing, theme switcher & settings
```

## Getting Started

Prerequisite: the [Flutter](https://docs.flutter.dev/get-started/install) stable SDK.

```sh
flutter pub get
flutter gen-l10n
flutter run
```

Quality checks:

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

## License

Released under the [MIT License](LICENSE).
