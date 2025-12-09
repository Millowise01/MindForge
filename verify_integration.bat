@echo off
echo ========================================
echo MindForge Integration Verification
echo ========================================
echo.

echo [1/5] Checking Node.js...
node --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Node.js not found
    exit /b 1
)
echo OK: Node.js installed

echo.
echo [2/5] Checking PostgreSQL...
psql --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: PostgreSQL not found
    exit /b 1
)
echo OK: PostgreSQL installed

echo.
echo [3/5] Checking Flutter...
flutter --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Flutter not found
    exit /b 1
)
echo OK: Flutter installed

echo.
echo [4/5] Testing Backend Health...
curl -s http://localhost:3000/api/health >nul 2>&1
if %errorlevel% neq 0 (
    echo WARNING: Backend not running or not accessible
    echo Please start backend: cd backend && npm run dev
) else (
    echo OK: Backend is running
)

echo.
echo [5/5] Checking Backend Dependencies...
cd backend
if not exist node_modules (
    echo WARNING: Backend dependencies not installed
    echo Please run: cd backend && npm install
) else (
    echo OK: Backend dependencies installed
)

cd ..
echo.
echo ========================================
echo Verification Complete
echo ========================================
echo.
echo Next Steps:
echo 1. Start backend: cd backend && npm run dev
echo 2. Start mobile: cd mobile && flutter run
echo 3. Follow INTEGRATION_GUIDE.md for testing
echo.
