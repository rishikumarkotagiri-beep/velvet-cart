# VelvetCart — Chic Smart Shopping, Price Tracker & Beauty Dupe Assistant

**VelvetCart** is a full-featured Android & Web shopping assistant inspired by **Buyhatke**, crafted with a luxury rose-champagne, lavender-cloud, and peach-sorbet boutique aesthetic.

## Core Buyhatke-Inspired Features
- **90-Day Interactive Price History Graph**: Inspect daily trends (30D / 60D / 90D), lowest-ever price, and average price across Indian e-commerce stores.
- **AI Buy Score & Fake-Sale Guard**: Automatically spots artificial pre-sale MRP hikes (`Buy Now`, `Wait for Drop`, `Fake Sale Alert`).
- **Cross-Store Comparison & Seller Trust Shield**: Side-by-side pricing across Nykaa, Myntra, Ajio, Tira, Purplle, Amazon India, Flipkart, and Meesho — including official-seller verification & counterfeit risk warnings.
- **Target Price Drop Alerts**: Set custom target alerts with instant drop simulation and persistent tracking.
- **One-Tap Auto-Coupon Simulator**: Test verified store coupons + bank card stacking offers on your cart total.
- **Spend Lens**: Multi-store expense analytics donut chart, monthly budget cap bar, and order receipt logging.
- **Grocery, Travel & Cab Compare**: Quick-commerce basket compare (Zepto, Blinkit, Instamart, BigBasket), flight/hotel fares, and Uber/Ola/Rapido/BluSmart cab fare compare.
- **In-App Protected Browser & Android Share Target**: Share links directly from Amazon, Flipkart, Myntra, or Nykaa into VelvetCart (`ACTION_SEND`).

## Extra Features
- **GlowDupes (Beauty & Skincare Dupe Finder)**: Match luxury favorites (Charlotte Tilbury, Dyson Airwrap, Rare Beauty, Laneige, Clinique, Sol de Janeiro) with 90%+ match affordable dupes.
- **Outfit & Vanity Budget Planner**: Organize wedding, date-night, vacay, and college looks against a target budget cap.
- **Big Indian Sale Drop Calendar**: Live countdowns & pro stacking tips for Nykaa Pink Love, Myntra EORS, Tira Red Carpet, Ajio & Amazon sales.
- **Glow Savings Jar & Girl Math Receipt Cards**: Track cumulative savings toward a dream splurge goal and share chic deal cards with besties.
- **Secure Authentication & Theme Studio**: Salted SHA-256 login/signup, 1-tap demo account (`ananya@velvetcart.in` / `Velvet@2026`), password reset, optional PIN lock, and 3 switchable pastel/luxe themes.

## Project Structure
- `lib/` — Flutter Android & Web application (Material UI, SQLite mobile storage, Web SharedPreferences fallback, WebView store browser)
- `backend/` — Node.js + Express REST API (`/api/auth/register`, `/api/auth/login`, `/api/products`, `/api/coupons`, `/api/alerts`, `/api/health`) + `Dockerfile` + Render blueprint (`render.yaml`)

## Local Development
```bash
# Flutter App
flutter pub get
flutter analyze
flutter test
flutter build apk --release

# Optional Node.js Backend
cd backend
npm install
npm test
npm start
```
