# MindForge - Quick Setup Instructions

## Fix PostgreSQL Connection Error

The error you're seeing means the database connection needs to be configured. Follow these steps:

### Step 1: Create Database

Open Command Prompt or PowerShell and run:

```bash
psql -U postgres
```

When prompted for password, enter your PostgreSQL password (default is often `postgres`).

Then create the database:

```sql
CREATE DATABASE mindforge;
\q
```

### Step 2: Configure Environment

In `backend` folder, create `.env` file:

```bash
cd backend
copy .env.example .env
```

Edit `.env` and update the DATABASE_URL with your PostgreSQL credentials:

```env
DATABASE_URL=postgresql://postgres:YOUR_PASSWORD@localhost:5432/mindforge
```

Replace `YOUR_PASSWORD` with your actual PostgreSQL password.

### Step 3: Run Migration

```bash
npm run migrate
```

You should see: `✓ Database migration completed`

### Step 4: Start Backend

```bash
npm run dev
```

---

## Alternative: Automated Setup

Run the setup script:

```bash
cd backend
setup.bat
```

This will:
1. Create .env file
2. Create database
3. Install dependencies
4. Run migrations

---

## Common Issues

### Issue: "password authentication failed"

**Solution**: Update DATABASE_URL in `.env` with correct password:
```env
DATABASE_URL=postgresql://postgres:YOUR_ACTUAL_PASSWORD@localhost:5432/mindforge
```

### Issue: "database does not exist"

**Solution**: Create database manually:
```bash
psql -U postgres -c "CREATE DATABASE mindforge;"
```

### Issue: "psql command not found"

**Solution**: Add PostgreSQL to PATH or use full path:
```bash
"C:\Program Files\PostgreSQL\16\bin\psql" -U postgres
```

### Issue: "role does not exist"

**Solution**: Use the correct PostgreSQL username (might be your Windows username):
```env
DATABASE_URL=postgresql://YOUR_USERNAME:YOUR_PASSWORD@localhost:5432/mindforge
```

---

## Quick Test

After setup, test the connection:

```bash
# Test database connection
psql postgresql://postgres:YOUR_PASSWORD@localhost:5432/mindforge -c "SELECT 1"

# Should return: 1

# Test backend
npm run dev

# In another terminal
curl http://localhost:3000/api/health

# Should return: {"status":"ok"}
```

---

## Default Credentials

If you just installed PostgreSQL, default credentials are usually:
- **Username**: `postgres`
- **Password**: `postgres` (or the password you set during installation)
- **Port**: `5432`
- **Host**: `localhost`

---

## Complete .env Example

```env
NODE_ENV=development
PORT=3000

# Update with your PostgreSQL credentials
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/mindforge

# These are pre-filled for development
DATABASE_ENCRYPTION_KEY=0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef
JWT_SECRET=your-super-secret-jwt-key-change-in-production-min-32-chars
JWT_EXPIRES_IN=7d

# Optional
MIXPANEL_TOKEN=
GOOGLE_CLIENT_ID=
GOOGLE_CLIENT_SECRET=
APPLE_CLIENT_ID=
APPLE_CLIENT_SECRET=
CORS_ORIGIN=*
```

---

## Verify Setup

1. Database exists:
```bash
psql -U postgres -l | findstr mindforge
```

2. Backend connects:
```bash
npm run migrate
# Should see: ✓ Database migration completed
```

3. Backend runs:
```bash
npm run dev
# Should see: ✓ MindForge API running on port 3000
```

4. API works:
```bash
curl http://localhost:3000/api/health
# Should return: {"status":"ok"}
```

---

## Need Help?

1. Check PostgreSQL is running:
   - Windows: Services → PostgreSQL should be "Running"
   - Or: `pg_isready`

2. Check PostgreSQL version:
   ```bash
   psql --version
   ```

3. Test connection manually:
   ```bash
   psql -U postgres -d mindforge
   ```

If you can connect manually but migration fails, the issue is in the `.env` file format.

---

**After fixing the connection, run `npm run migrate` again and it should work!**
