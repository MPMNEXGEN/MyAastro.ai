# 🚀 MyAstro AI — Production Deployment Guide

This guide walks you through deploying MyAstro AI to production with **$0/month hosting** (Render + Cloudflare Pages).

---

## 📋 Prerequisites

- GitHub account
- Flutter SDK 3.x installed locally
- Node.js 18+ installed locally
- Razorpay account (for payments)
- Firebase project (for auth & push notifications)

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

---

## 🖥️ Step 2: Deploy Backend (Render — Free Tier)

### Option A: Render Web Service (Recommended)

1. Push your code to GitHub (see Step 5 below)
2. Go to [render.com](https://render.com) → **New Web Service**
3. Connect your GitHub repository
4. Configure:
   - **Root Directory:** `backend`
   - **Build Command:** `npm install`
   - **Start Command:** `npm start`
   - **Instance Type:** Free
5. Add environment variables from `backend/.env`
6. Click **Create Web Service**

Your backend will be at: `https://myastro-backend.onrender.com`

### Option B: Docker (Any Platform)

```bash
cd backend
docker build -t myastro-backend .
docker run -p 3001:3001 --env-file .env myastro-backend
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
git commit -m "Initial commit: MyAstro AI production-ready"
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
| Frontend app | `https://myastro-ai.pages.dev` |
| AI Chat | Frontend → AI tab → Send message |
| Kundli | Frontend → Kundli tab → Generate chart |
| Horoscope | Frontend → Home → Today for Taurus |
| Panchang | Frontend → Panchang tab |

---

## 💰 Cost Summary

| Service | Plan | Monthly Cost |
|---------|------|-------------|
| Render (Backend) | Free | $0 |
| Cloudflare Pages (Frontend) | Free | $0 |
| GitHub (Code) | Free | $0 |
| Razorpay | Pay-per-transaction | Transaction fees only |
| Firebase | Spark (Free) | $0 |

**Total: $0/month** (excluding Razorpay transaction fees)

---

## ⚠️ Production Checklist

- [ ] `.env` is in `.gitignore` and NOT committed
- [ ] `API_BASE_URL` points to your production backend
- [ ] Razorpay keys are live (not test) for production
- [ ] Firebase is configured for production
- [ ] CORS_ORIGIN in backend matches your frontend domain
- [ ] App icons and splash screen added to `assets/icon/`
- [ ] `flutter build web --release` runs without errors
- [ ] Backend health endpoint returns 200 OK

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
| CORS errors | Set `CORS_ORIGIN` in backend `.env` to your frontend domain |
| Razorpay fails | Verify keys are correct and webhook is configured |
| Firebase not initializing | Check `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) |