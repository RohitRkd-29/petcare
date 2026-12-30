// PM2 process file: `pm2 start ecosystem.config.js && pm2 save`
module.exports = {
  apps: [
    {
      name: 'petcare',
      script: 'server/src/index.js',
      cwd: __dirname,
      instances: 1, // chat/video signalling uses in-memory socket rooms; keep 1 unless you add a Redis adapter
      env: { NODE_ENV: 'production' },
      max_memory_restart: '600M',
    },
  ],
};
