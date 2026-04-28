# DZExpress — Sophisticated Multi-Vendor Marketplace

> Algeria's modern multi-vendor marketplace. Flutter + Firebase Data Connect + Chargily Pay V2.

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                        Flutter App                          │
│  ┌─────────┐  ┌──────────┐  ┌────────────┐  ┌──────────┐  │
│  │  Auth   │  │   Shop   │  │  Product   │  │ Checkout │  │
│  │ Feature │  │ Feature  │  │  Feature   │  │ Feature  │  │
│  └────┬────┘  └────┬─────┘  └─────┬──────┘  └────┬─────┘  │
│       └────────────┴──────────────┴───────────────┘        │
│                     Riverpod Providers                       │
│                     Go Router Navigation                     │
└───────────────────────────┬─────────────────────────────────┘
                            │
          ┌─────────────────┼──────────────────┐
          │                 │                  │
   ┌──────▼──────┐  ┌───────▼──────┐  ┌───────▼──────┐
   │  Firebase   │  │   Firebase   │  │  Chargily    │
   │Data Connect │  │  Realtime DB │  │  Pay V2 API  │
   │(PostgreSQL) │  │ (Messaging / │  │  (Edahabia / │
   │             │  │ Order RT)    │  │  CIB Card)   │
   └──────┬──────┘  └──────────────┘  └──────┬───────┘
          │                                   │
   ┌──────▼──────────────────────────────────▼───────┐
   │              Firebase Cloud Functions             │
   │  • chargilyWebhook: verify signature, update DB  │
   │  • onNewMessage: RTDB real-time mirror            │
   └───────────────────────────────────────────────────┘
```

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | Flutter 3.x (Web, Android, iOS) |
| State | Riverpod 2 + code generation |
| Navigation | GoRouter |
| Database | Firebase Data Connect (Cloud SQL / PostgreSQL) |
| Real-time | Firebase Realtime Database |
| Auth | Firebase Authentication |
| Storage | Firebase Storage |
| Backend | Firebase Cloud Functions v2 (TypeScript) |
| Payments | Chargily Pay V2 (Edahabia + CIB) |
| Maps | flutter_map + OpenStreetMap |
| i18n | Flutter Intl (AR/FR/EN) + RTL support |

## Project Structure

```
lib/
├── core/
│   ├── constants/        # App constants, Algerian wilayas
│   ├── router/           # GoRouter config
│   ├── services/         # ChargilyService
│   ├── theme/            # AppTheme (Material 3, Algerian palette)
│   ├── utils/            # DzdFormatter
│   └── widgets/          # MainScaffold (responsive nav)
├── features/
│   ├── auth/             # Firebase Auth, locale provider
│   ├── shop/             # Shop models, CRUD
│   ├── product/          # Product Detail Page (responsive)
│   ├── checkout/         # Chargily integration, order flow
│   ├── orders/           # Order tracking
│   ├── messaging/        # Real-time chat
│   ├── home/             # Home page, search, categories
│   └── profile/          # User profile
└── l10n/                 # ARB files: AR, FR, EN
dataconnect/
├── schema/schema.gql     # PostgreSQL schema (15 tables)
├── queries/queries.gql   # 15+ Data Connect queries
└── mutations/mutations.gql # 20+ Data Connect mutations
functions/src/index.ts    # Cloud Functions (webhook + RT)
```

## Database Schema (PostgreSQL via Data Connect)

15 tables with full relational integrity:
- `users` → `shops` → `products` → `product_images` → `product_attributes` → `product_attribute_values`
- `orders` → `order_items`
- `reviews` (for both products and shops)
- `conversations` → `messages`
- `carts` → `cart_items`
- `notifications`
- `shop_analytics`

## Chargily Pay V2 Integration

```
User → Checkout Page
  → CheckoutController.initiatePayment()
  → ChargilyService.createCheckout()
  → Redirect to checkout.checkoutUrl
  → User pays on Chargily page
  → Chargily POSTs to /api/webhooks/chargily
  → chargilyWebhook Cloud Function:
      1. Verify HMAC-SHA256 signature
      2. Update order status in Data Connect
      3. Write real-time signal to RTDB
      4. Send FCM push notification
  → Flutter listens to RTDB → updates UI instantly
```

## Localization

Three languages with RTL/LTR switching:
- `ar` (Arabic) — RTL, primary market language
- `fr` (French) — LTR, widely spoken in Algeria
- `en` (English) — LTR, developer/international

Currency formatted as `1.500,00 DZD` (European style, standard in Algeria).

## Setup

1. **Firebase project**: Create project at console.firebase.google.com
2. **FlutterFire**: Run `flutterfire configure` to generate `lib/firebase_options.dart`
3. **Data Connect**: Run `firebase dataconnect:deploy` to deploy the schema
4. **Fonts**: Add Cairo & Poppins font files to `assets/fonts/`
5. **Code gen**: Run `dart run build_runner build --delete-conflicting-outputs`
6. **Chargily secrets**: `firebase functions:secrets:set CHARGILY_WEBHOOK_SECRET`
7. **Deploy functions**: `cd functions && npm install && firebase deploy --only functions`

## Environment Variables

```bash
# In-app (compile-time via --dart-define)
CHARGILY_API_KEY=your_key
CHARGILY_API_SECRET=your_secret

# Cloud Functions (Firebase Secrets)
CHARGILY_WEBHOOK_SECRET=your_webhook_secret
```
