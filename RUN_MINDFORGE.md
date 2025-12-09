# Run MindForge Application

## Option 1: Automated Start (Recommended)

Double-click `START_APP.bat` in the MindForge folder.

This will:
1. Start the backend server in one window
2. Start the mobile app in another window

---

## Option 2: Manual Start

### Terminal 1 - Backend
```bash
cd backend
npm run dev
```

Wait for: `✓ MindForge API running on port 3000`

### Terminal 2 - Mobile
```bash
cd mobile
flutter run
```

Select your device when prompted.

---

## Verify Everything is Running

### Check Backend
Open browser: http://localhost:3000/api/health

Should see: `{"status":"ok"}`

### Check Mobile
- App should open on your device/emulator
- Tap "Continue as Guest"
- Complete onboarding (3 screens)
- You should see the home dashboard

---

## Test the Connection

1. **Create Mood Entry**
   - Tap "Check Your Mood"
   - Select an emoji
   - Tap "Save Mood"
   - Should see "Mood saved" message

2. **Verify in Database**
   ```bash
   psql -U postgres -d mindforge -c "SELECT * FROM mood_entries;"
   ```
   You should see your mood entry!

---

## Troubleshooting

### Backend won't start
- Check PostgreSQL is running
- Verify `.env` file exists in backend folder
- Run: `npm run test-db` to test connection

### Mobile won't connect
- Check backend is running (http://localhost:3000/api/health)
- For Android emulator: API endpoint should be `http://10.0.2.2:3000/api`
- For iOS simulator: API endpoint should be `http://localhost:3000/api`
- Edit: `mobile/lib/utils/constants.dart`

### No devices found
```bash
flutter devices
```
If empty, start an emulator or connect a physical device.

---

## Stop the Application

- Close both terminal windows
- Or press `Ctrl+C` in each terminal

---

## Quick Commands

```bash
# Backend only
cd backend && npm run dev

# Mobile only
cd mobile && flutter run

# Test backend
curl http://localhost:3000/api/health

# Test database
cd backend && npm run test-db

# Check Flutter devices
flutter devices
```

---

**Everything should now be running and connected!** 🚀
