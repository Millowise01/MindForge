@echo off
echo ========================================
echo MindForge Backend Setup
echo ========================================
echo.

echo [1/4] Creating .env file...
if exist .env (
    echo .env already exists, skipping...
) else (
    copy .env.example .env
    echo .env created successfully
)

echo.
echo [2/4] Creating database...
psql -U postgres -c "CREATE DATABASE mindforge;" 2>nul
if %errorlevel% equ 0 (
    echo Database created successfully
) else (
    echo Database already exists or error occurred
)

echo.
echo [3/4] Installing dependencies...
call npm install

echo.
echo [4/4] Running migrations...
call npm run migrate

echo.
echo ========================================
echo Setup Complete!
echo ========================================
echo.
echo Next step: npm run dev
echo.
