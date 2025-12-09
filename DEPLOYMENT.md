# MindForge Production Deployment Guide

## Prerequisites

- PostgreSQL 14+ database (AWS RDS, Heroku Postgres, or self-hosted)
- Node.js 18+ hosting (AWS EC2, Heroku, Railway, Render)
- Domain with SSL certificate
- Mixpanel account (free tier available)

## Environment Setup

### 1. Generate Secure Keys

```bash
# Generate encryption key (32 bytes)
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"

# Generate JWT secret (64 bytes recommended)
node -e "console.log(require('crypto').randomBytes(64).toString('hex'))"
```

### 2. Configure Environment Variables

Set these in your hosting platform:

```
NODE_ENV=production
PORT=3000

DATABASE_URL=postgresql://user:password@host:5432/mindforge?sslmode=require
DATABASE_ENCRYPTION_KEY=<your-32-byte-hex-key>

JWT_SECRET=<your-jwt-secret>
JWT_EXPIRES_IN=7d

GOOGLE_CLIENT_ID=<google-oauth-client-id>
GOOGLE_CLIENT_SECRET=<google-oauth-secret>
APPLE_CLIENT_ID=<apple-oauth-client-id>
APPLE_CLIENT_SECRET=<apple-oauth-secret>

MIXPANEL_TOKEN=<mixpanel-project-token>

CORS_ORIGIN=https://yourdomain.com
```

### 3. Database Setup

```bash
# Run migrations
npm run migrate

# Optional: Load sample content
psql $DATABASE_URL < src/db/seed.sql
```

## Deployment Options

### Option 1: Heroku

```bash
# Install Heroku CLI
heroku login

# Create app
heroku create mindforge-api

# Add PostgreSQL
heroku addons:create heroku-postgresql:mini

# Set environment variables
heroku config:set NODE_ENV=production
heroku config:set DATABASE_ENCRYPTION_KEY=<key>
heroku config:set JWT_SECRET=<secret>
heroku config:set MIXPANEL_TOKEN=<token>
heroku config:set CORS_ORIGIN=https://yourdomain.com

# Deploy
git push heroku main

# Run migrations
heroku run npm run migrate
```

### Option 2: Railway

1. Connect GitHub repository
2. Add PostgreSQL plugin
3. Set environment variables in dashboard
4. Deploy automatically on push

### Option 3: AWS EC2 + RDS

```bash
# On EC2 instance
sudo apt update
sudo apt install nodejs npm postgresql-client

# Clone repository
git clone <repo-url>
cd backend
npm install

# Set up environment
cp .env.example .env
nano .env  # Edit with production values

# Run migrations
npm run migrate

# Use PM2 for process management
npm install -g pm2
pm2 start src/server.js --name mindforge-api
pm2 startup
pm2 save
```

### Option 4: Docker

```dockerfile
# Dockerfile
FROM node:18-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production
COPY . .
EXPOSE 3000
CMD ["npm", "start"]
```

```bash
docker build -t mindforge-api .
docker run -p 3000:3000 --env-file .env mindforge-api
```

## SSL/HTTPS Setup

### Using Nginx Reverse Proxy

```nginx
server {
    listen 443 ssl http2;
    server_name api.yourdomain.com;

    ssl_certificate /etc/letsencrypt/live/api.yourdomain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/api.yourdomain.com/privkey.pem;

    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
    }
}

server {
    listen 80;
    server_name api.yourdomain.com;
    return 301 https://$server_name$request_uri;
}
```

## Security Checklist

- [ ] `NODE_ENV=production` set
- [ ] Strong `JWT_SECRET` (64+ bytes)
- [ ] Strong `DATABASE_ENCRYPTION_KEY` (32 bytes)
- [ ] Database SSL enabled
- [ ] HTTPS enforced
- [ ] `CORS_ORIGIN` restricted to frontend domain
- [ ] Rate limiting enabled (default: 100 req/15min)
- [ ] Database backups configured
- [ ] Audit logs monitored
- [ ] OAuth credentials secured
- [ ] Firewall rules configured (only 443/80 open)

## Monitoring

### Health Check Endpoint

```bash
curl https://api.yourdomain.com/api/health
# Expected: {"status":"ok"}
```

### Database Connection

Monitor PostgreSQL connection pool:
- Max connections: 20
- Idle timeout: 30s
- Connection timeout: 2s

### Logs

```bash
# Heroku
heroku logs --tail

# PM2
pm2 logs mindforge-api

# Docker
docker logs -f <container-id>
```

## Backup Strategy

### Database Backups

```bash
# Daily backup script
pg_dump $DATABASE_URL > backup-$(date +%Y%m%d).sql

# Restore
psql $DATABASE_URL < backup-20240115.sql
```

### Automated Backups

- Heroku Postgres: Enable continuous protection
- AWS RDS: Configure automated snapshots
- Railway: Automatic daily backups included

## Scaling

### Horizontal Scaling

Backend is stateless and can scale horizontally:

```bash
# Heroku
heroku ps:scale web=3

# Docker Swarm
docker service scale mindforge-api=3

# Kubernetes
kubectl scale deployment mindforge-api --replicas=3
```

### Database Scaling

- Enable connection pooling (PgBouncer)
- Add read replicas for analytics queries
- Partition large tables (mood_entries, game_scores)

## Troubleshooting

### Database Connection Issues

```bash
# Test connection
psql $DATABASE_URL -c "SELECT 1"

# Check SSL requirement
psql "$DATABASE_URL?sslmode=require"
```

### JWT Token Issues

- Verify `JWT_SECRET` matches across deployments
- Check token expiration settings
- Validate Authorization header format: `Bearer <token>`

### CORS Errors

- Verify `CORS_ORIGIN` matches frontend URL exactly
- Include protocol (https://)
- No trailing slash

### Rate Limiting

Adjust in `src/server.js`:
```javascript
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 200  // Increase limit
});
```

## Performance Optimization

1. **Database Indexes**: Already included in schema
2. **Connection Pooling**: Configured (max 20)
3. **Compression**: Add gzip middleware if needed
4. **Caching**: Consider Redis for session data
5. **CDN**: Use CloudFront for static assets

## Compliance

### GDPR/Privacy

- Data export: `GET /api/user/export`
- Data deletion: `DELETE /api/user/account`
- Consent tracking: `settings.consent_*` fields
- Audit logs: `audit_logs` table

### Data Retention

Configure automatic cleanup:

```sql
-- Delete soft-deleted users after 30 days
DELETE FROM users WHERE deleted_at < NOW() - INTERVAL '30 days';

-- Archive old audit logs
CREATE TABLE audit_logs_archive AS 
SELECT * FROM audit_logs WHERE created_at < NOW() - INTERVAL '1 year';
```

## Support

For production issues:
1. Check health endpoint
2. Review application logs
3. Verify environment variables
4. Test database connectivity
5. Check SSL certificate expiration
