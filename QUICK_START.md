# MindForge - Quick Start Guide

Get MindForge running in 5 minutes.

## Prerequisites

- Node.js 18+
- PostgreSQL 14+
- Flutter 3.0+ (for mobile)

## Step 1: Backend Setup (2 minutes)

```bash
# Navigate to backend
cd backend

# Install dependencies
npm install

# Create environment file
cp .env.example .env

# Generate encryption key
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
# Copy output to DATABASE_ENCRYPTION_KEY in .env

# Generate JWT secret
node -e "console.log(require('crypto').randomBytes(64).toString('hex'))"
# Copy output to JWT_SECRET in .env

# Update DATABASE_URL in .env
# Example: postgresql://user:password@localhost:5432/mindforge

# Run database migration
npm run migrate

# Optional: Load sample sessions
psql $DATABASE_URL < src/db/seed.sql

# Start backend
npm run dev
```

✅ Backend running on `http://localhost:3000`

Test it:
```bash
curl http://localhost:3000/api/health
# Should return: {"status":"ok"}
```

## Step 2: Mobile App Setup (2 minutes)

```bash
# Navigate to mobile
cd mobile

# Install dependencies
flutter pub get

# Update API endpoint (for Android emulator)
# Edit lib/utils/constants.dart
# Change: static const String apiBaseUrl = 'http://10.0.2.2:3000/api';

# Run app
flutter run
```

✅ Mobile app running on your device/emulator

## Step 3: Test the Flow (1 minute)

1. **Register**: Create account with email/password or tap "Continue as Guest"
2. **Onboarding**: Tap through 3 screens (Next → Next → Get Started)
3. **Home**: See today actions dashboard
4. **Mood**: Tap "Check Your Mood" → Select emoji → Save
5. **Session**: Tap "Guided Session" → Select session → Play
6. **Game**: Tap "Memory Game" → Start → Play pattern memory
7. **Sleep**: Tap "Sleep Tools" → Enter sleep data → Save

## Common Issues

### Backend won't start
- Check PostgreSQL is running: `psql -l`
- Verify DATABASE_URL in .env
- Check port 3000 is available

### Mobile can't connect to backend
- **Android emulator**: Use `http://10.0.2.2:3000/api`
- **iOS simulator**: Use `http://localhost:3000/api`
- **Physical device**: Use your computer's IP (e.g., `http://192.168.1.100:3000/api`)

### Database migration fails
- Ensure PostgreSQL is running
- Check database credentials
- Verify database exists: `createdb mindforge`

## Environment Variables (Minimal)

Required in `backend/.env`:

```env
DATABASE_URL=postgresql://user:password@localhost:5432/mindforge
DATABASE_ENCRYPTION_KEY=<32-byte-hex-key>
JWT_SECRET=<64-byte-hex-key>
```

Optional:
```env
MIXPANEL_TOKEN=<your-token>
GOOGLE_CLIENT_ID=<your-id>
APPLE_CLIENT_ID=<your-id>
```

## Next Steps

- **Production**: See `DEPLOYMENT.md`
- **API Reference**: See `backend/README.md`
- **Mobile Guide**: See `mobile/README.md`
- **API Examples**: See `API_EXAMPLES.md`

## Quick Commands

```bash
# Backend
cd backend
npm run dev          # Development
npm test             # Run tests
npm run migrate      # Database migration

# Mobile
cd mobile
flutter run          # Run app
flutter test         # Run tests
flutter build apk    # Build Android
flutter build ios    # Build iOS
flutter build web    # Build Web
```

## Test Accounts

Create your own or use guest mode:

```bash
# Register via API
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"Test123!"}'

# Or use guest mode in the app
# Tap "Continue as Guest" on auth screen
```

## Verify Everything Works

```bash
# Backend health check
curl http://localhost:3000/api/health

# Register user
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@test.com","password":"test123"}'

# Login (save token from response)
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@test.com","password":"test123"}'

# Create mood entry (use token from login)
curl -X POST http://localhost:3000/api/mood \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"moodLevel":4,"tags":["happy"],"note":"Great day!"}'
```

## Support

- Check `README.md` for project overview
- Check `PROJECT_SUMMARY.md` for complete details
- Check acceptance checklists for verification
- Review API examples for usage patterns

---

**You're ready to go! 🚀**
