# 🚀 MyAstro AI — Hostinger VPS Quick Start

## Prerequisites on Hostinger

| Item | Action |
|------|--------|
| Domain | Buy at hostinger.com (e.g., `myastroai.com`) |
| VPS | KVM 2 plan (~$5–9/month), Ubuntu 22.04 |
| IP Address | Note from hPanel → VPS → Manage |

---

## Step 1: DNS Configuration (Hostinger hPanel)

Go to **Domains → Manage → DNS / Nameservers**, add:

| Type | Name | Value | TTL |
|------|------|-------|-----|
| A | @ | `YOUR_VPS_IP` | 1 hour |
| A | www | `YOUR_VPS_IP` | 1 hour |
| A | api | `YOUR_VPS_IP` | 1 hour |

Wait 5–30 minutes for propagation.

---

## Step 2: Connect to VPS via SSH

```bash
ssh root@YOUR_VPS_IP
```

---

## Step 3: Run Deployment Script

```bash
# Download the script
wget https://raw.githubusercontent.com/YOUR_USERNAME/myastro-ai/main/deploy-hostinger.sh

# Make executable
chmod +x deploy-hostinger.sh

# Run it
./deploy-hostinger.sh
```

**The script will:**
1. Update system packages
2. Install Node.js 18 + PM2
3. Clone your GitHub repo
4. Configure backend `.env`
5. Start backend with PM2 on port 3001
6. Configure Nginx reverse proxy
7. Setup firewall (ports 80, 443, 3001)
8. Install SSL certificates (Let's Encrypt)

---

## Step 4: Edit Environment Files (Critical)

After the script runs, edit these files on the VPS:

```bash
nano /root/myastro-ai/backend/.env
```

Set:
```env
RAZORPAY_KEY_ID=rzp_live_your_key_id
RAZORPAY_KEY_SECRET=your_key_secret
JWT_ACCESS_SECRET=your_strong_random_secret
JWT_REFRESH_SECRET=your_strong_random_secret
CORS_ORIGIN=https://yourname.com
```

Also edit your local `.env`:
```env
API_BASE_URL=https://api.yourname.com
```

---

## Step 5: Build & Upload Flutter Web

On your **local machine**:

```bash
cd "D:\shivaraj\MPM\MyAstro app"
flutter build web --release
```

Upload to VPS:
```bash
scp -r build/web/* root@YOUR_VPS_IP:/var/www/myastro-frontend/
```

On **VPS**, restart Nginx:
```bash
systemctl restart nginx
```

---

## Step 6: Verify

| URL | What to see |
|-----|-------------|
| `https://yourname.com` | MyAstro AI app |
| `https://api.yourname.com/api/health` | `{"success":true,...}` |

---

## Useful Commands

```bash
# Check backend status
pm2 status

# View backend logs
pm2 logs myastro-backend

# Restart backend
pm2 restart myastro-backend

# Check Nginx status
systemctl status nginx

# Test backend
curl https://api.yourname.com/api/health

# Renew SSL
certbot renew --dry-run
```

---

## 💰 Estimated Cost

| Item | Cost |
|------|------|
| Domain (.com/.in) | ~$10–15/year |
| VPS KVM 2 | ~$5–9/month |
| SSL (Let's Encrypt) | Free |
| **Total** | **~$6–$10/month** |

---

## 🆘 Support

If you encounter issues:
1. Check backend logs: `pm2 logs myastro-backend`
2. Check Nginx error log: `tail -f /var/log/nginx/error.log`
3. Verify SSL: `certbot certificates`
4. Test backend directly: `curl http://localhost:3001/api/health`