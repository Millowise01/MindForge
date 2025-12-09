# Test Authentication

## 1. Make sure backend is running

```bash
cd backend
npm run dev
```

Should see: `✓ MindForge API running on port 3000`

## 2. Test backend directly

```bash
# Test health
curl http://localhost:3000/api/health

# Test guest login
curl -X POST http://localhost:3000/api/auth/guest

# Test register
curl -X POST http://localhost:3000/api/auth/register -H "Content-Type: application/json" -d "{\"email\":\"test@test.com\",\"password\":\"test123\"}"

# Test login
curl -X POST http://localhost:3000/api/auth/login -H "Content-Type: application/json" -d "{\"email\":\"test@test.com\",\"password\":\"test123\"}"
```

## 3. Run mobile app

```bash
cd mobile
flutter run -d chrome
```

## 4. Test in app

1. Click "Continue as Guest" - should work
2. Or enter email/password and click "Sign Up"
3. Should navigate to onboarding

## Common Issues

### Backend not running
- Start it: `cd backend && npm run dev`

### CORS error
- Check backend .env has: `CORS_ORIGIN=*`
- Restart backend

### Connection refused
- Backend must be on port 3000
- Check: `http://localhost:3000/api/health`

### Error message shows
- Check browser console (F12)
- Check backend terminal for errors
- Error message will show what's wrong
