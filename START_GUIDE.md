# MindForge - Complete Startup Guide

## ✅ Pre-Flight Checklist

- [ ] PostgreSQL installed and running
- [ ] Node.js installed
- [ ] Flutter installed
- [ ] Database created
- [ ] Backend .env configured

---

## Step 1: Start Backend (Terminal 1)

```bash
cd backend
npm run dev
```

**Expected output:**
```
✓ MindForge API running on port 3000
✓ Environment: development
```

**If you see "EADDRINUSE" error:**
```bash
# Find and kill process on port 3000
netstat -ano | findstr :3000
taskkill /PID <PID_NUMBER> /F
npm run dev
```

**Test backend is working:**
```bash
curl http://localhost:3000/api/health
```
Should return: `{"status":"ok"}`

---

## Step 2: Start Mobile App (Terminal 2)

```bash
cd mobile
flutter run -d chrome
```

**App will open in Chrome browser**

---

## Step 3: Test the App

### Test 1: Guest Login
1. Click "Continue as Guest"
2. Should navigate to onboarding
3. Click "Next" → "Next" → "Get Started"
4. Should see home dashboard

### Test 2: Create Account
1. Enter email: `test@test.com`
2. Enter password: `test123`
3. Click "Sign Up"
4. Should navigate to onboarding

### Test 3: Mood Entry
1. From home, click "Check Your Mood"
2. Select an emoji (😄)
3. Select tags (optional)
4. Add note (optional)
5. Click "Save Mood"
6. Should see "Mood saved" message

### Test 4: Verify in Database
```bash
psql -U postgres -d mindforge -c "SELECT * FROM mood_entries;"
```
Should see your mood entry!

---

## Common Errors & Fixes

### Error: "Connection timeout"
**Cause:** Backend not running
**Fix:**
```bash
cd backend
npm run dev
```

### Error: "EADDRINUSE"
**Cause:** Port 3000 already in use
**Fix:**
```bash
netstat -ano | findstr :3000
taskkill /PID <PID> /F
```

### Error: "No devices found"
**Fix:** Run on Chrome
```bash
flutter run -d chrome
```

### Error: "Cannot connect to server"
**Cause:** Wrong API endpoint
**Fix:** Check `mobile/lib/utils/constants.dart`
```dart
static const String apiBaseUrl = 'http://localhost:3000/api';
```

### Error: "CORS policy"
**Cause:** CORS not configured
**Fix:** Check `backend/.env`
```env
CORS_ORIGIN=*
```
Then restart backend.

---

## Quick Commands Reference

```bash
# Backend
cd backend
npm run dev              # Start server
npm run test-db          # Test database connection
npm run migrate          # Run migrations

# Mobile
cd mobile
flutter run -d chrome    # Run on Chrome
flutter clean            # Clean build
flutter pub get          # Get dependencies

# Database
psql -U postgres -d mindforge                    # Connect to database
psql -U postgres -d mindforge -c "SELECT 1"      # Test connection
psql -U postgres -d mindforge -c "\dt"           # List tables

# Testing
curl http://localhost:3000/api/health            # Test backend
curl -X POST http://localhost:3000/api/auth/guest # Test guest login
```

---

## Full Reset (If Needed)

```bash
# 1. Stop all processes (Ctrl+C in terminals)

# 2. Reset database
psql -U postgres -c "DROP DATABASE mindforge;"
psql -U postgres -c "CREATE DATABASE mindforge;"

# 3. Run migration
cd backend
npm run migrate

# 4. Clear mobile app data
cd mobile
flutter clean
flutter pub get

# 5. Start fresh
cd backend && npm run dev
# In new terminal:
cd mobile && flutter run -d chrome
```

---

## Verify Everything Works

Run this complete test:

```bash
# Terminal 1: Start backend
cd backend && npm run dev

# Terminal 2: Test backend
curl http://localhost:3000/api/health
curl -X POST http://localhost:3000/api/auth/guest

# Terminal 3: Start mobile
cd mobile && flutter run -d chrome
```

All should work without errors!

---

## Success Indicators

✅ Backend shows: `✓ MindForge API running on port 3000`
✅ Health check returns: `{"status":"ok"}`
✅ Mobile app opens in Chrome
✅ Can click "Continue as Guest"
✅ Can complete onboarding
✅ Can see home dashboard
✅ Can create mood entry
✅ Mood entry appears in database

---

**If all checks pass, your app is fully functional!** 🎉
