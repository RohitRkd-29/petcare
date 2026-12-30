#!/usr/bin/env bash
# One-shot deploy for a Linux host: ./deploy.sh [--seed]
set -euo pipefail
cd "$(dirname "$0")"

need() { command -v "$1" >/dev/null 2>&1 || { echo "ERROR: '$1' is required but not installed."; exit 1; }; }
need node; need npm

NODE_MAJOR=$(node -p "process.versions.node.split('.')[0]")
if [ "$NODE_MAJOR" -lt 18 ]; then echo "ERROR: Node.js 18+ required (found $(node -v))"; exit 1; fi

if [ ! -f .env ]; then
  cp .env.example .env
  SECRET=$(node -e "console.log(require('crypto').randomBytes(48).toString('hex'))")
  sed -i.bak "s|^JWT_SECRET=.*|JWT_SECRET=${SECRET}|" .env && rm -f .env.bak
  echo ">> Created .env with a fresh JWT_SECRET. Review MONGO_URI and PUBLIC_URL in .env."
fi

echo ">> Installing dependencies and building the client..."
npm run setup

if [ "${1:-}" = "--seed" ]; then
  echo ">> Seeding demo data..."
  npm run seed
fi

if command -v pm2 >/dev/null 2>&1; then
  echo ">> Starting with PM2..."
  pm2 startOrRestart ecosystem.config.js --update-env
  pm2 save
  echo ">> Running. Logs: pm2 logs petcare"
else
  echo ">> PM2 not found. Install it for a managed process: npm i -g pm2"
  echo ">> Starting in the foreground (Ctrl+C to stop)..."
  npm start
fi
