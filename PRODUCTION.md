# 🚀 MyAstro AI — Production Deployment Guide

This guide walks you through deploying MyAstro AI to production with **$0/month hosting** (Render + Cloudflare Pages + Python ephemeris service).

---

## 🏗️ Architecture (Production)

```
┌─────────────┐      HTTP/JSON      ┌──────────────────┐      HTTP/JSON      ┌─────────────────┐
│ Flutter App │ ◄─────────────────► │  Node.js Backend │ ◄─────────────────► │ Python Service  │
│   (Web/     │                     │   (Port 3001)    │                     │   (Port 5000)   │
│   Android   │                     │                  │                     │                 │
│   iOS)      │                     │ Express + Gemini │                     │ Skyfield + JPL  │
└─────────────┘                     └────────┬─────────┘                     └────────┬────────┘
                                             │ HTTPS                              │ NASA JPL
                                             │                                     │ DE421
                                             ▼                                   ▼
                                     ┌─────────────┐                       ┌─────────────┐
                                     │ Google LLM  │                       │   Ephemeris │
                                     │  (Gemini)   │                       │   Service   │
                                     └─────────────┘                       └─────────────┘
```

---

## 📋 Prerequisites

- GitHub account
- Flutter SDK 3.x installed locally
- Node.js 18+ installed locally
- Python 3.10+ installed locally (for ephemeris service)
- Razorpay account (for payments)
- Firebase project (for auth & push notifications)
- Google AI Studio account (for Gemini API key)

---

## 🗂️ Step 1: Prepare Environment Variables

### Frontend (`.env`)
Copy the template and fill in your real values:

```bash
cp .env.example .env
```

Edit `.env` with your production values:
- `API_BASE_URL` — Your deployed backend URL (e.g., `https://myastro-backend.onrender.com`)
- `RAZORPAY_KEY_ID` / `RAZORPAY_KEY_SECRET` — From Razorpay dashboard
- `FIREBASE_*` — From Firebase project settings
- `GEMINI_API_KEY` — From Google AI Studio

**⚠️ Never commit `.env` to GitHub.** It's in `.gitignore`.

### Backend (`backend/.env`)
```bash
cd backend
cp .env.example .env
```

Fill in:
- `JWT_ACCESS_SECRET` / `JWT_REFRESH_SECRET` — Generate strong random strings
- `RAZORPAY_KEY_ID` / `RAZORPAY_KEY_SECRET` — From Razorpay dashboard
- `CORS_ORIGIN` — Your frontend domain (e.g., `https://myastro-ai.pages.dev`)
- `GEMINI_API_KEY` — From Google AI Studio
- `EPHEMERIS_SERVICE_URL` — Your Python service URL (e.g., `https://myastro-ephemeris.onrender.com`)

### Python Ephemeris Service (`backend/ephemeris-service/.env`)
Create if needed:
```env
PORT=5000
```

---

## 🖥️ Step 2: Deploy Backend (Node.js + Python — Render Free Tier)

### Option A: Render Web Services (Recommended)

#### 1. Push your code to GitHub (see Step 5 below)

#### 2. Deploy Node.js Backend on Render
1. Go to [render.com](https://render.com) → **New Web Service**
2. Connect your GitHub repository
3. Configure:
   - **Root Directory:** `backend`
   - **Build Command:** `npm install`
   - **Start Command:** `npm start`
   - **Instance Type:** Free
4. Add environment variables from `backend/.env`
5. Click **Create Web Service**

Your backend will be at: `https://myastro-backend.onrender.com`

#### 3. Deploy Python Ephemeris Service on Render
1. Go to [render.com](https://render.com) → **New Web Service**
2. Connect your GitHub repository
3. Configure:
   - **Root Directory:** `backend/ephemeris-service`
   - **Build Command:** `pip install -r requirements.txt`
   - **Start Command:** `python app.py`
   - **Instance Type:** Free
4. Add environment variables:
   - `PORT=5000`
5. Click **Create Web Service**

Your ephemeris service will be at: `https://myastro-ephemeris.onrender.com`

#### 4. Update Node.js Backend to Point to Python Service
In your Render Node.js service environment variables, set:
- `EPHEMERIS_SERVICE_URL=https://myastro-ephemeris.onrender.com`

### Option B: Docker (Any Platform)

```bash
cd backend
docker build -t myastro-backend .
docker run -p 3001:3001 --env-file .env myastro-backend

cd backend/ephemeris-service
docker build -t myastro-ephemeris .
docker run -p 5000:5000 --env-file .env myastro-ephemeris
```

---

## 🌐 Step 3: Deploy Frontend (Cloudflare Pages — Free)

1. Build the Flutter web app:

```bash
cd "D:\shivaraj\MPM\MyAstro app"
flutter pub get
flutter build web --release
```

2. Go to [pages.cloudflare.com](https://pages.cloudflare.com)
3. **Create a project** → Upload assets → Select `build/web/` folder
4. Or connect GitHub and set:
   - **Build command:** `flutter build web --release`
   - **Build output directory:** `build/web`

Your frontend will be at: `https://myastro-ai.pages.dev`

---

## 🔗 Step 4: Connect Frontend to Backend

Update `lib/main.dart` — the API base URL is now loaded from `.env`:

```dart
final apiBaseUrl = dotenv.env['API_BASE_URL'] ?? 'http://localhost:3001';
apiService.setBaseUrl(apiBaseUrl);
```

Make sure your `.env` has:
```
API_BASE_URL=https://myastro-backend.onrender.com
GEMINI_API_KEY=your_actual_gemini_key
```

Then rebuild:
```bash
flutter build web --release
```

---

## 📱 Step 5: Push to GitHub

### Initialize Git (if not already done)

```bash
cd "D:\shivaraj\MPM\MyAstro app"
git init
git add .
git commit -m "Initial commit: MyAstro AI production-ready with real ephemeris + LLM"
```

### Create GitHub Repository

1. Go to [github.com](https://github.com) → **New repository**
2. Name: `myastro-ai` (or your preferred name)
3. **Do NOT** initialize with README (we already have one)
4. Copy the repository URL

### Push to GitHub

```bash
git remote add origin https://github.com/YOUR_USERNAME/myastro-ai.git
git branch -M main
git push -u origin main
```

### Verify `.env` is NOT in GitHub

Check that `.env` is NOT listed in your GitHub repository files. It should be ignored by `.gitignore`.

---

## 🧪 Step 6: Test Production Deployment

| Feature | Test URL |
|---------|----------|
| Backend health | `https://myastro-backend.onrender.com/api/health` |
| Ephemeris health | `https://myastro-ephemeris.onrender.com/api/ephemeris/health` |
| Frontend app | `https://myastro-ai.pages.dev` |
| AI Chat | Frontend → AI tab → Send message |
| Kundli | Frontend → Kundli tab → Generate chart |
| Horoscope | Frontend → Home → Today for Taurus |
| Panchang | Frontend → Panchang tab |

---

## 💰 Cost Summary

| Service | Plan | Monthly Cost |
|---------|------|-------------|
| Render (Node.js Backend) | Free | $0 |
| Render (Python Ephemeris) | Free | $0 |
| Cloudflare Pages (Frontend) | Free | $0 |
| GitHub (Code) | Free | $0 |
| Razorpay | Pay-per-transaction | Transaction fees only |
| Firebase | Spark (Free) | $0 |
| Google Gemini API | Free tier | $0 (within limits) |

**Total: $0/month** (excluding Razorpay transaction fees)

---

## ⚠️ Production Checklist

- [ ] `.env` is in `.gitignore` and NOT committed
- [ ] `API_BASE_URL` points to your production backend
- [ ] `EPHEMERIS_SERVICE_URL` points to your Python service
- [ ] `GEMINI_API_KEY` is set in backend `.env`
- [ ] Razorpay keys are live (not test) for production
- [ ] Firebase is configured for production
- [ ] CORS_ORIGIN in backend matches your frontend domain
- [ ] App icons and splash screen added to `assets/icon/`
- [ ] `flutter build web --release` runs without errors
- [ ] Backend health endpoint returns 200 OK
- [ ] Ephemeris health endpoint returns 200 OK

---

## 🔄 Updating the App

1. Make your code changes
2. Test locally: `flutter run -d web-server`
3. Commit and push:
   ```bash
   git add .
   git commit -m "Your changes"
   git push origin main
   ```
4. Render and Cloudflare will auto-deploy from GitHub

---

## 🆘 Troubleshooting

| Issue | Solution |
|-------|----------|
| Backend spins down (Render free) | First request takes ~30s to wake up. Upgrade to Render Starter ($7/mo) to avoid. |
| Ephemeris service slow on first request | JPL DE421 file (~30MB) downloads on first cold start. Subsequent requests are fast. |
| CORS errors | Set `CORS_ORIGIN` in backend `.env` to your frontend domain |
| Razorpay fails | Verify keys are correct and webhook is configured |
| Firebase not initializing | Check `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) |
| Python service not responding | Check Render logs; ensure `PORT=5000` is set |

---

## 📁 File Structure for Deployment

```
myastro_app/
├── lib/                 # Flutter frontend
├── backend/             # Node.js API
│   ├── server.js        # Entry point
│   ├── routes/          # API endpoints
│   ├── services/        # API, LLM, Ephemeris client services
│   ├── .env             # Backend secrets (NOT committed)
│   └── .env.example     # Backend env template
├── backend/ephemeris-service/  # Python microservice
│   ├── app.py           # Flask + Skyfield + JPL DE421
│   ├── requirements.txt # Python dependencies
│   └── .env             # Python service secrets (NOT committed)
├── android/             # Android project
├── ios/                 # iOS project
├── web/                 # Web project
├── assets/              # App assets
├── .env                 # Frontend secrets (NOT committed)
├── .env.example         # Frontend env template
├── .gitignore           # Excludes .env, build/, node_modules/
├── docker-compose.yml   # Local development
├── PRODUCTION.md        # This file
└── README.md            # Project overview
```

---

## 📞 Support

If you encounter issues:
1. Check backend logs on Render dashboard
2. Check Python service logs on Render dashboard
3. Test backend directly: `curl https://myastro-backend.onrender.com/api/health`
4. Test ephemeris directly: `curl https://myastro-ephemeris.onrender.com/api/ephemeris/health`
5. Verify SSL: Both domains need valid HTTPS certificates