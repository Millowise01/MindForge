@echo off
echo ========================================
echo Starting MindForge Application
echo ========================================
echo.

echo Starting Backend Server...
start "MindForge Backend" cmd /k "cd backend && npm run dev"

timeout /t 3 /nobreak >nul

echo.
echo Starting Mobile App...
start "MindForge Mobile" cmd /k "cd mobile && flutter run"

echo.
echo ========================================
echo MindForge is starting!
echo ========================================
echo.
echo Backend: http://localhost:3000
echo Mobile: Check the Flutter window
echo.
echo Press any key to close this window...
pause >nul
