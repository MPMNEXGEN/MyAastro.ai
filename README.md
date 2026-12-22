# MyAstro AI

Cross-platform astrology app (Flutter) with a Node.js/Express backend. Features Vedic Kundli calculation, daily horoscope, Panchang, AI astrologer chat, Kundli matching, Razorpay payments, and multi-language support.

## 📱 Features

- **Home Dashboard** — Daily horoscope, Panchang, service grid
- **Kundli Calculator** — Birth chart with D1 Rashi, planetary positions, Vimshottari Dasha, Mangal Dosha
- **Kundli Matching** — 36-point Ashtakoot Guna Milan compatibility
- **AI Astrologer Chat** — 9 AI personas (Vedic, Tarot, Numerology, Relationships, Career, Corporate, Therapeutic, Cybernetic, Quantum)
- **Horoscope** — Daily / Weekly / Monthly / Yearly for all 12 zodiac signs
- **Panchang** — Tithi, Nakshatra, Yoga, Karan, Sunrise/Sunset, Rahu Kaal
- **Consult** — AI astrologer directory with per-minute rates
- **Payments** — Razorpay, UPI, Bank Transfer
- **Multi-language** — 16 Indian locales (EN, HI, BN, TE, MR, TA, GU, UR, KN, ML, OR, PA, SA, AS, NE)
- **Firebase** — Auth, Firestore, Crashlytics, Messaging

## 🏗️ Architecture

```
myastro_app/
├── lib/                 # Flutter frontend
│   ├── screens/         # All UI screens
│   ├── services/        # API, AI, Firebase, Payment services
│   ├── models/          # Data models
│   ├── widgets/         # Custom widgets (avatars)
│   ├── core/theme/      # App theme
│   └── l10n/            # Localization (en, hi, kn, ...)
├── backend/             # Node.js/Express API
│   ├── routes/          # API endpoints
│   ├── services/        # AI astrologer logic
│   ├── utils/           # Astrology calculations
│   ├── middleware/      # Auth middleware
│   ├── config/          # Environment config
│   └── server.js        # Entry point
├── android/             # Android project
├── ios/                 # iOS project
├── web/                 # Web project
├── assets/              # App assets
├── .env.example         # Frontend env template
├── backend/.env.example # Backend env template
├── docker-compose.yml   # Local development
└── PRODUCTION.md        # Production deployment guide
```

## 🚀 Quick Start (Local Development)

### Prerequisites
- Flutter SDK 3.x (`>=3.3.0 <4.0.0`)
- Node.js 18+

### 1. Install Dependencies

```bash
# Frontend
cd "D:\shivaraj\MPM\MyAstro app"
flutter pub get

# Backend
cd backend
npm install
```

### 2. Configure Environment

```bash
# Frontend
cp .env.example .env
# Edit .env with your API_BASE_URL and Razorpay keys

# Backend
cd backend
cp .env.example .env
# Edit .env with your JWT secrets and Razorpay keys
```

### 3. Start Backend

```bash
cd backend
npm start
# Backend runs on http://localhost:3001
```

### 4. Start Flutter App

```bash
cd "D:\shivaraj\MPM\MyAstro app"
flutter run -d web-server   # Web
flutter run                 # Android / iOS
```

## 🌍 Production Deployment

See **[PRODUCTION.md](PRODUCTION.md)** for complete step-by-step deployment to Render (backend) + Cloudflare Pages (frontend) at **$0/month**.

## 📤 Push to GitHub

```bash
cd "D:\shivaraj\MPM\MyAstro app"
git init
git add .
git commit -m "Initial commit: MyAstro AI production-ready"
git remote add origin https://github.com/YOUR_USERNAME/myastro-ai.git
git branch -M main
git push -u origin main
```

**⚠️ Important:** Do NOT commit `.env` files. They contain secrets and are in `.gitignore`.

## 🛠️ Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | Flutter 3.x, Dart |
| Backend | Node.js, Express |
| Payments | Razorpay |
| Auth | Firebase Auth |
| Database | Firestore |
| Hosting (Free) | Render + Cloudflare Pages |

## 📄 License

MIT