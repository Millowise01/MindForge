# MindForge - Integration & Testing Guide

Complete guide to ensure backend, database, and mobile app are properly connected.

## Prerequisites Checklist

- [ ] Node.js 18+ installed
- [ ] PostgreSQL 14+ installed and running
- [ ] Flutter 3.0+ installed
- [ ] Android Studio / Xcode (for mobile)

## Step 1: Database Setup (5 minutes)

### 1.1 Create Database

```bash
# Connect to PostgreSQL
psql -U postgres

# Create database
CREATE DATABASE mindforge;

# Exit psql
\q
```

### 1.2 Verify Database Connection

```bash
# Test connection
psql -U postgres -d mindforge -c "SELECT 1"
```

Expected output: `1`

## Step 2: Backend Setup (5 minutes)

### 2.1 Install Dependencies

```bash
cd backend
npm install
```

### 2.2 Configure Environment

```bash
# Copy template
cp .env.example .env
```

Edit `.env`:

```env
NODE_ENV=development
PORT=3000

# Update with your PostgreSQL credentials
DATABASE_URL=postgresql://postgres:password@localhost:5432/mindforge

# Generate keys
DATABASE_ENCRYPTION_KEY=<run: node -e "console.log(require('crypto').randomBytes(32).toString('hex'))">
JWT_SECRET=<run: node -e "console.log(require('crypto').randomBytes(64).toString('hex'))">

# Optional
MIXPANEL_TOKEN=
CORS_ORIGIN=*
```

### 2.3 Run Migrations

```bash
npm run migrate
```

Expected output: `✓ Database migration completed`

### 2.4 Load Sample Data (Optional)

```bash
psql $DATABASE_URL < src/db/seed.sql
```

### 2.5 Start Backend

```bash
npm run dev
```

Expected output:
```
✓ MindForge API running on port 3000
✓ Environment: development
```

### 2.6 Test Backend

Open new terminal:

```bash
# Test health endpoint
curl http://localhost:3000/api/health
```

Expected: `{"status":"ok"}`

```bash
# Test guest registration
curl -X POST http://localhost:3000/api/auth/guest
```

Expected: JSON with `token` and `user` fields

## Step 3: Mobile App Setup (5 minutes)

### 3.1 Install Dependencies

```bash
cd mobile
flutter pub get
```

### 3.2 Configure API Endpoint

Edit `lib/utils/constants.dart`:

**For Android Emulator:**
```dart
static const String apiBaseUrl = 'http://10.0.2.2:3000/api';
```

**For iOS Simulator:**
```dart
static const String apiBaseUrl = 'http://localhost:3000/api';
```

**For Physical Device:**
```dart
// Replace with your computer's IP address
static const String apiBaseUrl = 'http://192.168.1.100:3000/api';
```

To find your IP:
- Windows: `ipconfig`
- Mac/Linux: `ifconfig` or `ip addr`

### 3.3 Run Mobile App

```bash
flutter run
```

Or select device in IDE and run.

## Step 4: Integration Testing

### 4.1 Test Authentication Flow

1. **Open App** → Should see auth screen
2. **Tap "Continue as Guest"** → Should navigate to onboarding
3. **Complete Onboarding** → Tap Next → Next → Get Started
4. **Verify Home Screen** → Should see 4 action cards

### 4.2 Test Mood Tracking

1. **Tap "Check Your Mood"**
2. **Select emoji** (e.g., 😄)
3. **Select 2 tags** (e.g., "happy", "calm")
4. **Add note** (optional)
5. **Tap "Save Mood"**
6. **Verify success** → Should see "Mood saved" message
7. **Check backend**:
   ```bash
   # Get token from app logs or register via API
   curl -X GET http://localhost:3000/api/mood \
     -H "Authorization: Bearer YOUR_TOKEN"
   ```

### 4.3 Test Session Player

1. **Go back to home**
2. **Tap "Guided Session"**
3. **Select any session**
4. **Select duration** (1, 5, or 10 min)
5. **Tap play button**
6. **Verify timer** → Should count down
7. **Tap stop** → Should log completion

### 4.4 Test Memory Game

1. **Go back to home**
2. **Tap "Memory Game"**
3. **Tap "Start Game"**
4. **Watch pattern** (tiles light up)
5. **Repeat pattern** (tap same tiles)
6. **Complete game** → Should save score

### 4.5 Test Sleep Diary

1. **Go back to home**
2. **Tap "Sleep Tools"**
3. **Select date**
4. **Select quality** (1-5)
5. **Adjust hours** (slider)
6. **Add notes** (optional)
7. **Tap "Save Sleep Entry"**

### 4.6 Test Profile & Settings

1. **Tap profile icon** (top right)
2. **Toggle consent switches**
3. **Tap "Export My Data"** → Should copy to clipboard
4. **Verify emergency resources** → Should display hotline numbers

### 4.7 Test Offline Mode

1. **Stop backend** (Ctrl+C in backend terminal)
2. **Create mood entry** → Should save offline
3. **Verify offline indicator** → Cloud icon in home screen
4. **Restart backend** → `npm run dev`
5. **Reopen app** → Should sync offline data

## Step 5: Verify Database

### 5.1 Check Data in Database

```bash
psql $DATABASE_URL
```

```sql
-- Check users
SELECT id, email, is_guest, created_at FROM users;

-- Check mood entries
SELECT id, user_id, mood_level, tags, created_at FROM mood_entries;

-- Check sleep entries
SELECT id, user_id, sleep_date, quality, hours FROM sleep_entries;

-- Check game scores
SELECT id, user_id, game_type, score, created_at FROM game_scores;

-- Check session logs
SELECT id, user_id, session_id, duration_completed, completed FROM session_logs;

-- Exit
\q
```

## Step 6: Test All API Endpoints

### 6.1 Authentication

```bash
# Register
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@test.com","password":"test123"}'

# Save token from response
TOKEN="<paste-token-here>"

# Login
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@test.com","password":"test123"}'

# Guest
curl -X POST http://localhost:3000/api/auth/guest
```

### 6.2 Mood Endpoints

```bash
# Create mood
curl -X POST http://localhost:3000/api/mood \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"moodLevel":4,"tags":["happy","calm"],"note":"Great day!"}'

# Get moods
curl -X GET http://localhost:3000/api/mood \
  -H "Authorization: Bearer $TOKEN"

# Get trends
curl -X GET http://localhost:3000/api/mood/trends?days=7 \
  -H "Authorization: Bearer $TOKEN"
```

### 6.3 Sleep Endpoints

```bash
# Create sleep entry
curl -X POST http://localhost:3000/api/sleep \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"sleepDate":"2024-01-15","quality":4,"hours":7.5,"notes":"Slept well"}'

# Get sleep entries
curl -X GET http://localhost:3000/api/sleep \
  -H "Authorization: Bearer $TOKEN"
```

### 6.4 Session Endpoints

```bash
# Get sessions
curl -X GET http://localhost:3000/api/sessions \
  -H "Authorization: Bearer $TOKEN"

# Log session (use session ID from above)
curl -X POST http://localhost:3000/api/sessions/log \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"sessionId":"550e8400-e29b-41d4-a716-446655440001","durationCompleted":300,"completed":true}'
```

### 6.5 Game Endpoints

```bash
# Save score
curl -X POST http://localhost:3000/api/games/score \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"gameType":"pattern_memory","score":850,"durationSeconds":120}'

# Get scores
curl -X GET http://localhost:3000/api/games/scores \
  -H "Authorization: Bearer $TOKEN"

# Get stats
curl -X GET http://localhost:3000/api/games/stats \
  -H "Authorization: Bearer $TOKEN"
```

### 6.6 User Endpoints

```bash
# Get profile
curl -X GET http://localhost:3000/api/user/profile \
  -H "Authorization: Bearer $TOKEN"

# Get settings
curl -X GET http://localhost:3000/api/user/settings \
  -H "Authorization: Bearer $TOKEN"

# Update settings
curl -X PUT http://localhost:3000/api/user/settings \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"consentAnalytics":true,"consentNotifications":true}'

# Export data
curl -X GET http://localhost:3000/api/user/export \
  -H "Authorization: Bearer $TOKEN"
```

## Troubleshooting

### Backend Issues

**Port already in use:**
```bash
# Windows
netstat -ano | findstr :3000
taskkill /PID <PID> /F

# Mac/Linux
lsof -ti:3000 | xargs kill -9
```

**Database connection failed:**
- Check PostgreSQL is running: `pg_isready`
- Verify credentials in .env
- Check DATABASE_URL format

**Migration failed:**
- Drop and recreate database: `dropdb mindforge && createdb mindforge`
- Run migration again: `npm run migrate`

### Mobile Issues

**Cannot connect to backend:**
- Verify API endpoint in constants.dart
- For Android emulator, use `10.0.2.2` not `localhost`
- Check backend is running: `curl http://localhost:3000/api/health`
- Check firewall settings

**Build errors:**
```bash
flutter clean
flutter pub get
flutter run
```

**Token not persisting:**
- Check SharedPreferences permissions
- Clear app data and reinstall

### Network Issues

**CORS errors:**
- Set `CORS_ORIGIN=*` in backend .env for development
- Restart backend after changing .env

**Timeout errors:**
- Increase timeout in connection_test.dart
- Check network connectivity
- Verify backend is accessible from device

## Verification Checklist

- [ ] Backend starts without errors
- [ ] Database migrations complete
- [ ] Health endpoint returns 200
- [ ] Mobile app builds successfully
- [ ] Guest login works
- [ ] Email registration works
- [ ] Mood entry saves to database
- [ ] Sleep entry saves to database
- [ ] Session logs to database
- [ ] Game score saves to database
- [ ] Offline mode works
- [ ] Data syncs when back online
- [ ] Settings update works
- [ ] Data export works
- [ ] Account deletion works
- [ ] All screens navigate correctly
- [ ] App is responsive on different screen sizes

## Performance Testing

### Load Testing Backend

```bash
# Install Apache Bench
# Windows: Download from Apache website
# Mac: brew install httpd
# Linux: apt-get install apache2-utils

# Test health endpoint
ab -n 1000 -c 10 http://localhost:3000/api/health

# Test with authentication (create test-requests.txt with POST data)
ab -n 100 -c 5 -p test-requests.txt -T application/json http://localhost:3000/api/mood
```

### Mobile Performance

- Test on low-end device (Android 5.0+)
- Test with slow network (Chrome DevTools throttling)
- Monitor memory usage in Android Studio Profiler
- Check frame rate (should be 60fps)

## Production Readiness

Before deploying:

- [ ] Update API endpoint to production URL
- [ ] Set strong JWT_SECRET and DATABASE_ENCRYPTION_KEY
- [ ] Enable HTTPS on backend
- [ ] Set CORS_ORIGIN to production domain
- [ ] Configure OAuth credentials
- [ ] Test on physical devices
- [ ] Run security audit
- [ ] Set up monitoring
- [ ] Configure backups
- [ ] Test disaster recovery

## Support

If issues persist:
1. Check backend logs
2. Check mobile app logs (flutter logs)
3. Verify database connectivity
4. Test API endpoints with curl
5. Review error messages carefully

---

**All systems should be connected and functional after following this guide.**
