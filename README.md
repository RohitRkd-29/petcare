# PetCare Platform

One backend + one MongoDB database serving three portals:

| Portal | URL | Who |
|---|---|---|
| User (pet owner) | `/` | Pet owners: pets, vets/nutritionists, shop, content |
| Professional | `/pro` | Veterinarians & nutritionists: appointments, video consults, prescriptions, diet plans, earnings |
| Admin / Support | `/admin` | Super admin, support, content manager, finance (role-based access) |

Stack: React 18 + Vite (client), Node.js + Express + Socket.io (server), MongoDB (Mongoose).
The Express server also serves the built React app, so a deployment is a single Node process + MongoDB.

## Requirements
- Node.js 18+ and MongoDB 6/7 (or Docker, which provides both)

## Configure
1. **`config/app.config.json`** – company name, logo, favicon, theme colours, currency/locale, commission %, tax, shipping, feature flags, payment provider, SEO, seed credentials.
   Put your logo in `config/branding/` and point `company.logo` to it (`/branding/yourlogo.png`).
   Most of these can also be changed live in **Admin → Settings** (these overrides are stored in the DB).
2. **`.env`** (copy from `.env.example`) – secrets: `MONGO_URI`, `JWT_SECRET` (required), `PUBLIC_URL`, optional SMTP / Twilio / Razorpay keys.

## Deploy

**Docker (easiest)**
```bash
cp .env.example .env        # set JWT_SECRET
docker compose up -d --build
docker compose exec app node server/src/seed.js   # optional demo data
```

**Plain server / VM (with PM2)**
```bash
cp .env.example .env        # set MONGO_URI, JWT_SECRET
./deploy.sh --seed          # installs, builds client, starts with PM2 (omit --seed for an empty DB)
```
Or manually: `npm run setup && npm run seed && npm start`. Put nginx/Caddy in front for HTTPS (WebSockets must be proxied for chat/video).

**Local development**: `npm run install:all`, then `npm run dev:server` and `npm run dev:client` (Vite proxies the API).

## Demo logins (only after seeding)
| Role | Email | Password |
|---|---|---|
| Super admin | admin@petcare.local | Admin@12345 |
| Support / Content / Finance | support@ / content@ / finance@petcare.local | Admin@12345 |
| Pet owner | user@petcare.local | Demo@12345 |
| Vets | doctor1@ … doctor7@petcare.local | Demo@12345 |
| Nutritionists | nutritionist8@ … nutritionist10@petcare.local | Demo@12345 |
| Pending approval | doctor11@, nutritionist12@petcare.local | Demo@12345 |

Admin sign-in uses an emailed OTP; without SMTP the code is printed in the server log (and shown on screen outside production).

## Before going live
- Set `features.demoLogins` to `false` in `config/app.config.json` (hides demo-login shortcuts).
- Don't seed production, or change the seeded passwords immediately. If no admin exists the server creates one from `seedData` in the config — change that password on first login.
- Set a strong `JWT_SECRET`, `PUBLIC_URL`, and serve over HTTPS.
- Payments: `payment.provider` is `mock` by default; set `razorpay` and add keys for real payments.
- Back up MongoDB and the `uploads/` folder.

## Notes
- Seed images are Unsplash URLs (emoji fallbacks appear if offline); replace with your own in Admin.
- Health/breed content follows a draft → review → approved → published workflow.
- `npm run seed -- --reset` wipes and reseeds demo data.
