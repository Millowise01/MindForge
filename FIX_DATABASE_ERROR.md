# Fix Database Connection Error

## The Error You're Seeing

```
Error: SASL: SCRAM-SERVER-FIRST-MESSAGE: client password must be a string
```

This means the PostgreSQL connection string in `.env` is not configured correctly.

---

## Quick Fix (3 Steps)

### Step 1: Create the database

```bash
psql -U postgres -c "CREATE DATABASE mindforge;"
```

Enter your PostgreSQL password when prompted.

### Step 2: Create .env file

```bash
cd backend
copy .env.example .env
```

### Step 3: Edit .env file

Open `backend\.env` and update this line:

```env
DATABASE_URL=postgresql://postgres:YOUR_PASSWORD@localhost:5432/mindforge
```

Replace `YOUR_PASSWORD` with your actual PostgreSQL password.

**Common passwords**: `postgres`, `admin`, or the password you set during PostgreSQL installation.

### Step 4: Test connection

```bash
npm run test-db
```

You should see:
```
✓ Connection successful!
✓ Server time: ...
✓ Connected to database: mindforge
```

### Step 5: Run migration

```bash
npm run migrate
```

You should see:
```
✓ Database migration completed
```

---

## Still Not Working?

### Find Your PostgreSQL Password

**Option 1**: Check during installation
- You set this when you installed PostgreSQL
- Common defaults: `postgres`, `admin`, `root`

**Option 2**: Reset password
```bash
psql -U postgres
ALTER USER postgres PASSWORD 'newpassword';
\q
```

Then update `.env`:
```env
DATABASE_URL=postgresql://postgres:newpassword@localhost:5432/mindforge
```

### Check PostgreSQL is Running

**Windows**:
1. Press `Win + R`
2. Type `services.msc`
3. Find "postgresql-x64-XX" service
4. Status should be "Running"

Or run:
```bash
pg_isready
```

Should return: `accepting connections`

### Verify Database Exists

```bash
psql -U postgres -l
```

Look for `mindforge` in the list. If not there:
```bash
psql -U postgres -c "CREATE DATABASE mindforge;"
```

---

## Complete Working Example

Here's a complete `.env` file that works:

```env
NODE_ENV=development
PORT=3000

# Update password here
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/mindforge

# Pre-filled for development (don't change these)
DATABASE_ENCRYPTION_KEY=0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef
JWT_SECRET=your-super-secret-jwt-key-change-in-production-min-32-chars
JWT_EXPIRES_IN=7d

CORS_ORIGIN=*
```

---

## Test Everything Works

```bash
# 1. Test database connection
npm run test-db

# 2. Run migration
npm run migrate

# 3. Start backend
npm run dev

# 4. Test API (in new terminal)
curl http://localhost:3000/api/health
```

All should work without errors!

---

## Common DATABASE_URL Formats

```env
# Standard format
DATABASE_URL=postgresql://username:password@host:port/database

# Examples:
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/mindforge
DATABASE_URL=postgresql://admin:admin123@localhost:5432/mindforge
DATABASE_URL=postgresql://myuser:mypass@localhost:5432/mindforge

# With special characters in password (URL encode them)
# @ becomes %40
# : becomes %3A
# / becomes %2F
DATABASE_URL=postgresql://postgres:p%40ssw0rd@localhost:5432/mindforge
```

---

## Need More Help?

Run this to see detailed connection info:

```bash
npm run test-db
```

This will show exactly what's wrong with your connection.

---

**After fixing, run `npm run migrate` and it should work!** ✅
