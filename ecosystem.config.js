module.exports = {
  apps: [
    {
      name: '6688casino-app',
      script: 'server.js',
      instances: 'max',
      exec_mode: 'cluster',
      watch: false,
      max_memory_restart: '1G',
      env: {
        NODE_ENV: 'production',
        PORT: 3000,
      },
      env_production: {
        NODE_ENV: 'production',
        PORT: 3000,
      },
      log_date_format: 'YYYY-MM-DD HH:mm Z',
      error_file: '/var/log/6688casino/error.log',
      out_file: '/var/log/6688casino/access.log',
      log_file: '/var/log/6688casino/combined.log',
      time: true,
      autorestart: true,
      restart_delay: 1000,
      max_restarts: 10,
      min_uptime: '10s',
      kill_timeout: 5000,
    },
    {
      name: '6688casino-static',
      script: 'serve',
      env: {
        PM2_SERVE_PATH: './out',
        PM2_SERVE_PORT: 3001,
        PM2_SERVE_SPA: 'true',
        PM2_SERVE_HOMEPAGE: '/index.html'
      },
      instances: 1,
      exec_mode: 'fork',
      watch: false,
      autorestart: true,
    }
  ],

  deploy: {
    production: {
      user: 'root',
      host: process.env.VPS_HOST || '6688casino.com',
      ref: 'origin/main',
      repo: 'git@github.com:your-username/6688casino.git',
      path: '/var/www/6688casino',
      'pre-deploy-local': '',
      'post-deploy': 'npm ci --legacy-peer-deps && npm run build && pm2 reload ecosystem.config.js --env production',
      'pre-setup': 'mkdir -p /var/log/6688casino'
    }
  }
};