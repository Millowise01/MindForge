# MindForge Backend API

Production-ready backend for MindForge mental health and cognitive training platform.

## Features

- **Authentication**: Email, OAuth (Google/Apple), Guest mode
- **Data Privacy**: AES-256-GCM encryption for sensitive fields
- **Security**: JWT tokens, HTTPS enforcement, rate limiting, helmet protection
- **Analytics**: Mixpanel integration for user events
- **Data Control**: Complete export and deletion workflows
- **Audit Trail**: All critical operations logged

## Quick Start

### Prerequisites

- Node.js 18+
- PostgreSQL 14+

### Installation

```bash
cd backend
npm install
```

### Configuration

1. Copy environment template:
```bash
copy .env.example .env
```

2. Generate encryption key:
```bash
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
```

3. Update `.env` with your values:
   - `DATABASE_URL`: PostgreSQL connection string
   - `DATABASE_ENCRYPTION_KEY`: 32-byte hex key from step 2
   - `JWT_SECRET`: Random secure string
   - `MIXPANEL_TOKEN`: Your Mixpanel project token
   - OAuth credentials (optional)

### Database Setup

```bash
npm run migrate
```

### Run Development Server

```bash
npm run dev
```

Server runs on `http://localhost:3000`

### Run Production Server

```bash
NODE_ENV=production npm start
```

## API Documentation

Base URL: `/api`

### Authentication

#### Register
```http
POST /auth/register
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "securePassword123"
}

Response: { "token": "jwt...", "user": { "id": "uuid", "email": "..." } }
```

#### Login
```http
POST /auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "securePassword123"
}

Response: { "token": "jwt...", "user": { "id": "uuid", "email": "..." } }
```

#### Guest Login
```http
POST /auth/guest

Response: { "token": "jwt...", "user": { "id": "uuid", "isGuest": true } }
```

#### OAuth Callback
```http
POST /auth/oauth
Content-Type: application/json

{
  "provider": "google",
  "providerId": "google-user-id",
  "email": "user@example.com"
}

Response: { "token": "jwt...", "user": { "id": "uuid", "email": "..." } }
```

### Mood Tracking

All mood endpoints require `Authorization: Bearer <token>` header.

#### Create Mood Entry
```http
POST /mood
Content-Type: application/json

{
  "moodLevel": 4,
  "tags": ["calm", "focused"],
  "note": "Feeling good after meditation"
}

Response: { "id": "uuid", "mood_level": 4, "tags": [...], "created_at": "..." }
```

#### Get Mood Entries
```http
GET /mood?limit=30&offset=0

Response: [{ "id": "uuid", "moodLevel": 4, "tags": [...], "note": "...", "createdAt": "..." }]
```

#### Get Mood Trends
```http
GET /mood/trends?days=7

Response: [{ "date": "2024-01-15", "avg_mood": 3.8, "count": 2 }]
```

### Sleep Tracking

#### Create Sleep Entry
```http
POST /sleep
Content-Type: application/json

{
  "sleepDate": "2024-01-15",
  "quality": 4,
  "hours": 7.5,
  "notes": "Slept well"
}

Response: { "id": "uuid", "sleep_date": "2024-01-15", "quality": 4, "hours": 7.5, "created_at": "..." }
```

#### Get Sleep Entries
```http
GET /sleep?limit=30&offset=0

Response: [{ "id": "uuid", "sleepDate": "2024-01-15", "quality": 4, "hours": 7.5, "notes": "...", "createdAt": "..." }]
```

#### Get Sleep Trends
```http
GET /sleep/trends?days=7

Response: [{ "sleep_date": "2024-01-15", "quality": 4, "hours": 7.5 }]
```

### Guided Sessions

#### Get Sessions
```http
GET /sessions?category=meditation

Response: [{ "id": "uuid", "title": "...", "description": "...", "duration_minutes": 10, "category": "...", "audio_url": "..." }]
```

#### Log Session
```http
POST /sessions/log
Content-Type: application/json

{
  "sessionId": "uuid",
  "durationCompleted": 600,
  "completed": true
}

Response: { "id": "uuid", "created_at": "..." }
```

#### Get Session History
```http
GET /sessions/history?limit=30&offset=0

Response: [{ "id": "uuid", "session_id": "uuid", "title": "...", "duration_completed": 600, "completed": true, "created_at": "..." }]
```

#### Toggle Favorite
```http
POST /sessions/favorite
Content-Type: application/json

{
  "sessionId": "uuid"
}

Response: { "favorited": true }
```

#### Get Favorites
```http
GET /sessions/favorites

Response: [{ "id": "uuid", "title": "...", "description": "...", "duration_minutes": 10, "category": "...", "audio_url": "..." }]
```

### Cognitive Games

#### Save Game Score
```http
POST /games/score
Content-Type: application/json

{
  "gameType": "pattern_memory",
  "score": 850,
  "durationSeconds": 120,
  "metadata": { "level": 3, "accuracy": 0.85 }
}

Response: { "id": "uuid", "created_at": "..." }
```

#### Get Game Scores
```http
GET /games/scores?gameType=pattern_memory&limit=30&offset=0

Response: [{ "id": "uuid", "game_type": "...", "score": 850, "duration_seconds": 120, "metadata": {...}, "created_at": "..." }]
```

#### Get Game Stats
```http
GET /games/stats?gameType=pattern_memory

Response: [{ "game_type": "pattern_memory", "plays": 15, "best_score": 950, "avg_score": 780 }]
```

### User Profile & Settings

#### Get Profile
```http
GET /user/profile

Response: { "id": "uuid", "email": "...", "is_guest": false, "created_at": "..." }
```

#### Get Settings
```http
GET /user/settings

Response: { "user_id": "uuid", "consent_analytics": true, "consent_notifications": true, "theme": "dark", "notifications_enabled": true, ... }
```

#### Update Settings
```http
PUT /user/settings
Content-Type: application/json

{
  "consentAnalytics": true,
  "consentNotifications": true,
  "theme": "dark",
  "notificationsEnabled": true
}

Response: { "user_id": "uuid", "consent_analytics": true, ... }
```

#### Export Data
```http
GET /user/export

Response: {
  "user": {...},
  "settings": {...},
  "moodEntries": [...],
  "sleepEntries": [...],
  "sessionLogs": [...],
  "gameScores": [...],
  "checklistItems": [...],
  "exportedAt": "2024-01-15T10:30:00Z"
}
```

#### Delete Account
```http
DELETE /user/account

Response: { "message": "Account deleted successfully" }
```

#### Get Emergency Contacts
```http
GET /user/emergency-contacts

Response: [{ "id": "uuid", "name": "...", "phone": "...", "createdAt": "..." }]
```

#### Add Emergency Contact
```http
POST /user/emergency-contacts
Content-Type: application/json

{
  "name": "John Doe",
  "phone": "+1234567890"
}

Response: { "id": "uuid", "created_at": "..." }
```

### Health Check
```http
GET /health

Response: { "status": "ok" }
```

## Security Features

1. **Encryption at Rest**: Sensitive fields (notes, emergency contacts) encrypted with AES-256-GCM
2. **Encryption in Transit**: HTTPS enforced in production
3. **Authentication**: JWT tokens with configurable expiration
4. **Rate Limiting**: 100 requests per 15 minutes per IP
5. **Helmet**: Security headers protection
6. **CORS**: Configurable origin restrictions
7. **Audit Logs**: Critical operations tracked

## Analytics Events

Tracked via Mixpanel:
- `app_open`: User logs in
- `onboarding_complete`: User completes onboarding
- `mood_submitted`: Mood entry created
- `session_started`: Session playback started
- `session_completed`: Session completed
- `game_started`: Game initiated
- `game_completed`: Game finished with score
- `sleep_entry_saved`: Sleep entry created

## Database Schema

See `src/db/schema.sql` for complete schema.

Key tables:
- `users`: User accounts
- `settings`: User preferences and consent
- `mood_entries`: Mood tracking data
- `sleep_entries`: Sleep tracking data
- `sessions`: Content library
- `session_logs`: Completion history
- `game_scores`: Cognitive game results
- `favorites`: User favorites
- `checklist_items`: Sleep routine checklist
- `emergency_contacts`: Crisis contacts (encrypted)
- `audit_logs`: Operation audit trail

## Production Deployment

1. Set `NODE_ENV=production`
2. Use strong `JWT_SECRET` and `DATABASE_ENCRYPTION_KEY`
3. Configure PostgreSQL with SSL
4. Set up HTTPS reverse proxy (nginx/CloudFront)
5. Configure `CORS_ORIGIN` to your frontend domain
6. Enable database backups
7. Monitor audit logs regularly

## Testing

Run tests:
```bash
npm test
```

## Error Handling

All endpoints return consistent error format:
```json
{
  "error": "Error message description"
}
```

HTTP status codes:
- `200`: Success
- `201`: Created
- `400`: Bad request
- `401`: Unauthorized
- `404`: Not found
- `409`: Conflict
- `500`: Internal server error

## Support

For issues or questions, refer to the main MindForge documentation.
