# MyAstro AI

Cross-platform astrology app (Flutter) with a Node.js/Express backend and Python ephemeris microservice. Features Vedic Kundli calculation with **real NASA JPL ephemeris data**, daily horoscope, Panchang, AI astrologer chat with **Google Gemini LLM**, Kundli matching, Razorpay payments, and multi-language support.

## 🏗️ Architecture

```
┌─────────────┐      HTTP/JSON      ┌──────────────────┐      HTTP/JSON      ┌─────────────────┐
│ Flutter App │ ◄─────────────────► │  Node.js Backend │ ◄─────────────────► │ Python Service  │
│   Web/      │                     │   (Port 3001)    │                     │   (Port 5000)   │
│   Android   │                     │ Express + Gemini │                     │ Skyfield + JPL  │
│   iOS)      │                     │                  │                     │ DE421 Ephemeris │
└─────────────┘                     └────────┬─────────┘                     └────────┬────────┘
                                             │ HTTPS                              │ NASA JPL
                                             │                                     │ DE421
                                             ▼                                   ▼
                                     ┌─────────────┐                       ┌─────────────┐
                                     │ Google LLM  │                       │   Ephemeris │
                                     │  (Gemini)   │                       │   Service   │
                                     └─────────────┘                       └─────────────┘
```

### Tech Stack

| Layer | Technology | Purpose |
|-------|-----------|---------|
| Frontend | Flutter 3.x, Dart | Cross-platform UI (Web, Android, iOS) |
| Backend | Node.js, Express | API server, payments, auth |
| Ephemeris | Python, Flask, Skyfield | Real planetary positions (NASA JPL DE421) |
| AI | Google Gemini 1.5 Flash | Real LLM astrologer responses |
| Payments | Razorpay | UPI, cards, bank transfer |
| Auth | Firebase Auth | User authentication |
| Database | Firestore | User data, chat history |
| Hosting (Free) | Render + Cloudflare Pages | $0/month deployment |

---

## 📱 Features

- **Home Dashboard** — Daily horoscope, Panchang, service grid
- **Kundli Calculator** — Birth chart with **real NASA JPL ephemeris** data, D1 Rashi, planetary positions, Vimshottari Dasha, Mangal Dosha
- **Kundli Matching** — 36-point Ashtakoot Guna Milan compatibility
- **AI Astrologer Chat** — 9 AI personas (Vedic, Tarot, Numerology, Relationships, Career, Corporate, Therapeutic, Cybernetic, Quantum) with **real Gemini LLM**
- **Horoscope** — Daily / Weekly / Monthly / Yearly for all 12 zodiac signs
- **Panchang** — Tithi, Nakshatra, Yoga, Karan, Sunrise/Sunset, Rahu Kaal
- **Consult** — AI astrologer directory with per-minute rates
- **Payments** — Razorpay, UPI, Bank Transfer
- **Multi-language** — 16 Indian locales (EN, HI, BN, TE, MR, TA, GU, UR, KN, ML, OR, PA, SA, AS, NE)
- **Firebase** — Auth, Firestore, Crashlytics, Messaging

---

## 🚀 Quick Start (Local Development)

### Prerequisites
- Flutter SDK 3.x (`>=3.3.0 <4.0.0`)
- Node.js 18+
- Python 3.10+

### 1. Install Dependencies

```bash
# Frontend
cd "D:\shivaraj\MPM\MyAstro app"
flutter pub get

# Backend
cd backend
npm install

# Python Ephemeris Service
cd backend/ephemeris-service
pip install -r requirements.txt
```

### 2. Configure Environment

```bash
# Frontend
cp .env.example .env
# Edit .env with API_BASE_URL, GEMINI_API_KEY, Razorpay keys

# Backend
cd backend
cp .env.example .env
# Edit .env with JWT secrets, Razorpay keys, GEMINI_API_KEY, CORS_ORIGIN
```

### 3. Start All Services (3 terminals)

**Terminal 1 — Python Ephemeris Service:**
```bash
cd "D:\shivaraj\MPM\MyAstro app\backend\ephemeris-service"
python app.py
# Runs on http://localhost:5000
```

**Terminal 2 — Node.js Backend:**
```bash
cd "D:\shivaraj\MPM\MyAstro app\backend"
npm start
# Runs on http://localhost:3001
```

**Terminal 3 — Flutter App:**
```bash
cd "D:\shivaraj\MPM\MyAstro app"
flutter run -d web-server --web-port 8080
# Runs on http://localhost:8080
```

### 4. Test All Endpoints

| Endpoint | Method | URL |
|----------|--------|-----|
| Backend Health | GET | `http://localhost:3001/api/health` |
| Ephemeris Health | GET | `http://localhost:5000/api/ephemeris/health` |
| Kundli Calculate | POST | `http://localhost:3001/api/kundli/calculate` |
| AI Chat | POST | `http://localhost:3001/api/ai/chat` |
| Horoscope | GET | `http://localhost:3001/api/horoscope?sign=Taurus&period=daily` |
| Panchang | GET | `http://localhost:3001/api/panchang?date=2026-12-21&location=Bengaluru` |
| Astrologers | GET | `http://localhost:3001/api/astrologers` |

---

## 🌍 Production Deployment

See **[PRODUCTION.md](PRODUCTION.md)** for complete step-by-step deployment to Render (backend + ephemeris) + Cloudflare Pages (frontend) at **$0/month**.

See **[HOSTINGER-QUICKSTART.md](HOSTINGER-QUICKSTART.md)** for Hostinger VPS deployment.

---

## 📤 Push to GitHub

```bash
cd "D:\shivaraj\MPM\MyAstro app"
git init
git add .
git commit -m "Initial commit: MyAstro AI with real ephemeris + LLM"
git remote add origin https://github.com/YOUR_USERNAME/myastro-ai.git
git branch -M main
git push -u origin main
```

**⚠️ Important:** Do NOT commit `.env` files. They contain secrets and are in `.gitignore`.

---

## 📁 Project Structure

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
│   ├── server.js        # Entry point
│   ├── routes/          # API endpoints (ai, kundli, panchang, horoscope, payment, astrologer, admin, auth)
│   ├── services/        # api_service, ai_service, astro_service, llm-service, ephemeris-client, payment_service, firebase_service, admin_catalog_service
│   ├── .env             # Backend secrets (NOT committed)
│   └── .env.example     # Backend env template
├── backend/ephemeris-service/  # Python microservice
│   ├── app.py           # Flask + Skyfield + NASA JPL DE421
│   ├── requirements.txt # Python dependencies
│   ├── Dockerfile       # Container config
│   └── .env             # Python service secrets (NOT committed)
├── android/             # Android project
├── ios/                 # iOS project
├── web/                 # Web project
├── assets/              # App assets
├── .env                 # Frontend secrets (NOT committed)
├── .env.example         # Frontend env template
├── .gitignore           # Excludes .env, build/, node_modules/
├── docker-compose.yml   # Local development (3 services)
├── nginx-frontend.conf  # Nginx config for Flutter web
├── PRODUCTION.md        # Production deployment guide
├── HOSTINGER-QUICKSTART.md  # Hostinger VPS guide
└── README.md            # This file
```

---

## 🛠️ Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | Flutter 3.x, Dart |
| Backend | Node.js, Express |
| Ephemeris | Python, Flask, Skyfield 1.55, NASA JPL DE421 |
| AI | Google Gemini 1.5 Flash |
| Payments | Razorpay |
| Auth | Firebase Auth |
| Database | Firestore |
| Hosting (Free) | Render + Cloudflare Pages |

---

## 📄 License

MIT