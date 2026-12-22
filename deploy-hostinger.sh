#!/bin/bash
# =============================================================================
# MyAstro AI — Hostinger VPS Deployment Script
# Run this script on your Hostinger VPS (Ubuntu 22.04)
# =============================================================================

set -e

# ---------- Configuration ----------
DOMAIN="yourname.com"           # <-- CHANGE THIS
API_DOMAIN="api.yourname.com"   # <-- CHANGE THIS
EMAIL="your@email.com"          # <-- CHANGE THIS for Let's Encrypt
VPS_USER="root"
BACKEND_DIR="/root/myastro-ai/backend"
FRONTEND_DIR="/var/www/myastro-frontend"
# -----------------------------------

echo "=============================================="
echo "  MyAstro AI — Hostinger VPS Deployment"
echo "=============================================="
echo ""

# ---------- Step 1: System Update ----------
echo "[1/10] Updating system packages..."
apt update && apt upgrade -y
apt install -y curl wget git nginx certbot python3-certbot-nginx ufw

# ---------- Step 2: Install Node.js 18 ----------
echo "[2/10] Installing Node.js 18..."
if ! command -v node &> /dev/null; then
  curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
  apt install -y nodejs
fi
node --version
npm --version

# ---------- Step 3: Install PM2 ----------
echo "[3/10] Installing PM2 process manager..."
npm install -g pm2

# ---------- Step 4: Clone Repository ----------
echo "[4/10] Cloning repository..."
if [ ! -d "/root/myastro-ai" ]; then
  git clone https://github.com/YOUR_USERNAME/myastro-ai.git /root/myastro-ai
else
  cd /root/myastro-ai && git pull origin main
fi

# ---------- Step 5: Configure Backend ----------
echo "[5/10] Configuring backend..."
cd /root/myastro-ai/backend

if [ ! -f .env ]; then
  cp .env.example .env
  echo ""
  echo "⚠️  IMPORTANT: Edit /root/myastro-ai/backend/.env with your real values!"
  echo "   - RAZORPAY_KEY_ID / RAZORPAY_KEY_SECRET"
  echo "   - JWT_ACCESS_SECRET / JWT_REFRESH_SECRET"
  echo "   - CORS_ORIGIN=https://$DOMAIN"
  echo ""
  read -p "Press Enter after editing .env file..."
fi

npm install --production

# ---------- Step 6: Start Backend with PM2 ----------
echo "[6/10] Starting backend with PM2..."
pm2 delete myastro-backend 2>/dev/null || true
pm2 start server.js --name myastro-backend
pm2 save
pm2 startup

# ---------- Step 7: Configure Nginx ----------
echo "[7/10] Configuring Nginx..."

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

# ---------- Step 8: Firewall ----------
echo "[8/10] Configuring firewall..."
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw allow 3001/tcp
echo "y" | ufw enable

# ---------- Step 9: SSL Certificates ----------
echo "[9/10] Installing SSL certificates..."
certbot --nginx -d $DOMAIN -d www.$DOMAIN -d $API_DOMAIN --email $EMAIL --agree-tos --non-interactive

# ---------- Step 10: Build Frontend (Manual Step) ----------
echo "[10/10] Frontend build instructions..."
echo ""
echo "=============================================="
echo "  MANUAL STEP REQUIRED — Build Flutter Web"
echo "=============================================="
echo ""
echo "On your LOCAL machine (not this VPS), run:"
echo ""
echo "  cd \"D:\\shivaraj\\MPM\\MyAstro app\""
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
echo "  1. Edit .env files with real credentials"
echo "  2. Build and upload Flutter web build"
echo "  3. Visit https://$DOMAIN to see your app"
echo "  4. Backend API at https://$API_DOMAIN/api/health"
echo ""