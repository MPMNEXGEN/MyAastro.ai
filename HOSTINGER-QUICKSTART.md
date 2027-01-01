# 🚀 MyAstro AI — Hostinger VPS Quick Start

This guide walks you through deploying MyAstro AI on **Hostinger VPS** with:
- **Node.js Backend** (port 3001) — Express + Razorpay + Firebase
- **Python Ephemeris Service** (port 5000) — Skyfield + NASA JPL DE421
- **Flutter Web Frontend** — Nginx reverse proxy

---

## 📋 Prerequisites on Hostinger

| Item | Action |
|------|--------|
| Domain | Buy at hostinger.com (e.g., `myastroai.com`) |
| VPS | KVM 2 plan (~$5–9/month), Ubuntu 22.04 |
| IP Address | Note from hPanel → VPS → Manage |

---

## 🌐 Step 1: DNS Configuration (Hostinger hPanel)

Go to **Domains → Manage → DNS / Nameservers**, add:

| Type | Name | Value | TTL |
|------|------|-------|-----|
| A | @ | `YOUR_VPS_IP` | 1 hour |
| A | www | `YOUR_VPS_IP` | 1 hour |
| A | api | `YOUR_VPS_IP` | 1 hour |

Wait 5–30 minutes for propagation.

---

## 🔑 Step 2: Connect to VPS via SSH

```bash
ssh root@YOUR_VPS_IP
```

---

## 🚀 Step 3: Run Deployment Script

Create the deployment script on your VPS:

```bash
nano deploy-myastro.sh
```

Paste the following:

```bash
#!/bin/bash
set -e

echo "=============================================="
echo "  MyAstro AI — Hostinger VPS Deployment"
echo "=============================================="

# ---------- Configuration ----------
DOMAIN="yourname.com"           # <-- CHANGE THIS
API_DOMAIN="api.yourname.com"   # <-- CHANGE THIS
EPHEMERIS_DOMAIN="ephemeris.yourname.com"  # <-- CHANGE THIS
EMAIL="your@email.com"          # <-- CHANGE THIS for Let's Encrypt
# -----------------------------------

# ---------- Step 1: System Update ----------
echo "[1/12] Updating system packages..."
apt update && apt upgrade -y
apt install -y curl wget git nginx certbot python3-certbot-nginx ufw python3-pip

# ---------- Step 2: Install Node.js 18 ----------
echo "[2/12] Installing Node.js 18..."
if ! command -v node &> /dev/null; then
  curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
  apt install -y nodejs
fi
node --version
npm --version

# ---------- Step 3: Install Python 3 ----------
echo "[3/12] Installing Python 3..."
apt install -y python3 python3-pip python3-venv

# ---------- Step 4: Install PM2 ----------
echo "[4/12] Installing PM2 process manager..."
npm install -g pm2

# ---------- Step 5: Clone Repository ----------
echo "[5/12] Cloning repository..."
if [ ! -d "/root/myastro-ai" ]; then
  git clone https://github.com/YOUR_USERNAME/myastro-ai.git /root/myastro-ai
else
  cd /root/myastro-ai && git pull origin main
fi

# ---------- Step 6: Configure Backend (.env) ----------
echo "[6/12] Configuring backend..."
cd /root/myastro-ai/backend

if [ ! -f .env ]; then
  cp .env.example .env
  echo ""
  echo "⚠️  IMPORTANT: Edit /root/myastro-ai/backend/.env with your real values!"
  echo "   - GEMINI_API_KEY (from Google AI Studio)"
  echo "   - RAZORPAY_KEY_ID / RAZORPAY_KEY_SECRET"
  echo "   - JWT_ACCESS_SECRET / JWT_REFRESH_SECRET"
  echo "   - CORS_ORIGIN=https://$DOMAIN"
  echo "   - EPHEMERIS_SERVICE_URL=http://localhost:5000"
  echo ""
  read -p "Press Enter after editing .env file..."
fi

npm install --production

# ---------- Step 7: Configure Python Ephemeris Service ----------
echo "[7/12] Configuring Python Ephemeris Service..."
cd /root/myastro-ai/backend/ephemeris-service

if [ ! -f .env ]; then
  echo "PORT=5000" > .env
fi

python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt

# ---------- Step 8: Start Backend with PM2 ----------
echo "[8/12] Starting backend with PM2..."
cd /root/myastro-ai/backend
pm2 delete myastro-backend 2>/dev/null || true
pm2 start server.js --name myastro-backend
pm2 save
pm2 startup

# ---------- Step 9: Start Python Ephemeris Service with PM2 ----------
echo "[9/12] Starting Python ephemeris service with PM2..."
cd /root/myastro-ai/backend/ephemeris-service
source venv/bin/activate
pm2 delete myastro-ephemeris 2>/dev/null || true
pm2 start app.py --interpreter python3 --name myastro-ephemeris
pm2 save

# ---------- Step 10: Configure Nginx ----------
echo "[10/12] Configuring Nginx..."

# Backend Nginx config
cat > /etc/nginx/sites-available/myastro-backend << EOF
server {
    listen 80;
    server_name $API_DOMAIN;

    location / {
        proxy_pass http://localhost:3001;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host \$host;
        proxy_cache_bypass \$http_upgrade;
    }
}
EOF

ln -sf /etc/nginx/sites-available/myastro-backend /etc/nginx/sites-enabled/

# Ephemeris Nginx config
cat > /etc/nginx/sites-available/myastro-ephemeris << EOF
server {
    listen 80;
    server_name $EPHEMERIS_DOMAIN;

    location / {
        proxy_pass http://localhost:5000;
        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_cache_bypass \$http_upgrade;
    }
}
EOF

ln -sf /etc/nginx/sites-available/myastro-ephemeris /etc/nginx/sites-enabled/

# Frontend Nginx config
mkdir -p /var/www/myastro-frontend

cat > /etc/nginx/sites-available/myastro-frontend << EOF
server {
    listen 80;
    listen [::]:80;
    server_name $DOMAIN www.$DOMAIN;

    root /var/www/myastro-frontend;
    index index.html;

    location / {
        try_files \$uri \$uri/ /index.html;
    }

    location /api/ {
        proxy_pass https://$API_DOMAIN;
        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
    }

    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
}
EOF

ln -sf /etc/nginx/sites-available/myastro-frontend /etc/nginx/sites-enabled/

# Remove default site if exists
rm -f /etc/nginx/sites-enabled/default

nginx -t
systemctl restart nginx

# ---------- Step 11: Firewall ----------
echo "[11/12] Configuring firewall..."
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw allow 3001/tcp
ufw allow 5000/tcp
echo "y" | ufw enable

# ---------- Step 12: SSL Certificates ----------
echo "[12/12] Installing SSL certificates..."
certbot --nginx -d $DOMAIN -d www.$DOMAIN -d $API_DOMAIN -d $EPHEMERIS_DOMAIN --email $EMAIL --agree-tos --non-interactive

echo ""
echo "=============================================="
echo "  MANUAL STEP REQUIRED — Build Flutter Web"
echo "=============================================="
echo ""
echo "On your LOCAL machine (not this VPS), run:"
echo ""
echo "  cd \"D:\\shivaraj\\MPM\\MyAstro app\""
echo "  flutter pub get"
echo "  flutter build web --release"
echo ""
echo "Then upload the build/web/ contents to this VPS:"
echo ""
echo "  scp -r build/web/* root@$(hostname -I | awk '{print \$1}'):/var/www/myastro-frontend/"
echo ""
echo "After uploading, restart Nginx:"
echo ""
echo "  systemctl restart nginx"
echo ""
echo "=============================================="
echo ""
echo "✅ Deployment script completed!"
echo ""
echo "Next steps:"
echo "  1. Edit .env files with real credentials (Gemini API key, Razorpay keys, JWT secrets)"
echo "   2. Build and upload Flutter web build"
echo "   3. Visit https://$DOMAIN to see your app"
echo "   4. Backend API at https://$API_DOMAIN/api/health"
echo "   5. Ephemeris API at https://$EPHEMERIS_DOMAIN/api/ephemeris/health"
echo ""