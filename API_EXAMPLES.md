# MindForge API Usage Examples

Complete request/response examples for all endpoints.

## Authentication Flow

### 1. Register New User

```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "SecurePass123!"
  }'
```

Response:
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "email": "user@example.com"
  }
}
```

### 2. Login Existing User

```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "SecurePass123!"
  }'
```

### 3. Guest Mode

```bash
curl -X POST http://localhost:3000/api/auth/guest
```

Response:
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "550e8400-e29b-41d4-a716-446655440001",
    "isGuest": true
  }
}
```

### 4. OAuth (Google/Apple)

```bash
curl -X POST http://localhost:3000/api/auth/oauth \
  -H "Content-Type: application/json" \
  -d '{
    "provider": "google",
    "providerId": "google-user-123456",
    "email": "user@gmail.com"
  }'
```

## Mood Tracking

### Track Mood

```bash
curl -X POST http://localhost:3000/api/mood \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "moodLevel": 4,
    "tags": ["calm", "focused"],
    "note": "Feeling productive after morning meditation"
  }'
```

Response:
```json
{
  "id": "660e8400-e29b-41d4-a716-446655440000",
  "mood_level": 4,
  "tags": ["calm", "focused"],
  "created_at": "2024-01-15T10:30:00.000Z"
}
```

### Get Mood History

```bash
curl -X GET "http://localhost:3000/api/mood?limit=10&offset=0" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

Response:
```json
[
  {
    "id": "660e8400-e29b-41d4-a716-446655440000",
    "moodLevel": 4,
    "tags": ["calm", "focused"],
    "note": "Feeling productive after morning meditation",
    "createdAt": "2024-01-15T10:30:00.000Z"
  },
  {
    "id": "660e8400-e29b-41d4-a716-446655440001",
    "moodLevel": 3,
    "tags": ["neutral"],
    "note": null,
    "createdAt": "2024-01-14T15:20:00.000Z"
  }
]
```

### Get Mood Trends

```bash
curl -X GET "http://localhost:3000/api/mood/trends?days=7" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

Response:
```json
[
  {
    "date": "2024-01-15",
    "avg_mood": 4.0,
    "count": 1
  },
  {
    "date": "2024-01-14",
    "avg_mood": 3.5,
    "count": 2
  }
]
```

## Sleep Tracking

### Log Sleep

```bash
curl -X POST http://localhost:3000/api/sleep \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "sleepDate": "2024-01-15",
    "quality": 4,
    "hours": 7.5,
    "notes": "Slept well, woke up refreshed"
  }'
```

Response:
```json
{
  "id": "770e8400-e29b-41d4-a716-446655440000",
  "sleep_date": "2024-01-15",
  "quality": 4,
  "hours": 7.5,
  "created_at": "2024-01-15T08:00:00.000Z"
}
```

### Get Sleep History

```bash
curl -X GET "http://localhost:3000/api/sleep?limit=7" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### Get Sleep Trends

```bash
curl -X GET "http://localhost:3000/api/sleep/trends?days=30" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

## Guided Sessions

### Get All Sessions

```bash
curl -X GET http://localhost:3000/api/sessions \
  -H "Authorization: Bearer YOUR_TOKEN"
```

Response:
```json
[
  {
    "id": "550e8400-e29b-41d4-a716-446655440001",
    "title": "Calm Breathing",
    "description": "Simple breathing exercise to reduce anxiety",
    "duration_minutes": 5,
    "category": "breathing",
    "audio_url": "https://example.com/audio/calm-breathing.mp3"
  },
  {
    "id": "550e8400-e29b-41d4-a716-446655440002",
    "title": "Body Scan Meditation",
    "description": "Progressive relaxation through body awareness",
    "duration_minutes": 10,
    "category": "meditation",
    "audio_url": "https://example.com/audio/body-scan.mp3"
  }
]
```

### Filter by Category

```bash
curl -X GET "http://localhost:3000/api/sessions?category=meditation" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### Log Session Completion

```bash
curl -X POST http://localhost:3000/api/sessions/log \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "sessionId": "550e8400-e29b-41d4-a716-446655440001",
    "durationCompleted": 300,
    "completed": true
  }'
```

### Get Session History

```bash
curl -X GET http://localhost:3000/api/sessions/history \
  -H "Authorization: Bearer YOUR_TOKEN"
```

Response:
```json
[
  {
    "id": "880e8400-e29b-41d4-a716-446655440000",
    "session_id": "550e8400-e29b-41d4-a716-446655440001",
    "title": "Calm Breathing",
    "duration_completed": 300,
    "completed": true,
    "created_at": "2024-01-15T10:30:00.000Z"
  }
]
```

### Add to Favorites

```bash
curl -X POST http://localhost:3000/api/sessions/favorite \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "sessionId": "550e8400-e29b-41d4-a716-446655440001"
  }'
```

Response:
```json
{
  "favorited": true
}
```

### Get Favorites

```bash
curl -X GET http://localhost:3000/api/sessions/favorites \
  -H "Authorization: Bearer YOUR_TOKEN"
```

## Cognitive Games

### Save Game Score

```bash
curl -X POST http://localhost:3000/api/games/score \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "gameType": "pattern_memory",
    "score": 850,
    "durationSeconds": 120,
    "metadata": {
      "level": 3,
      "accuracy": 0.85,
      "mistakes": 2
    }
  }'
```

Response:
```json
{
  "id": "990e8400-e29b-41d4-a716-446655440000",
  "created_at": "2024-01-15T11:00:00.000Z"
}
```

### Get Game Scores

```bash
curl -X GET "http://localhost:3000/api/games/scores?gameType=pattern_memory&limit=10" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

Response:
```json
[
  {
    "id": "990e8400-e29b-41d4-a716-446655440000",
    "game_type": "pattern_memory",
    "score": 850,
    "duration_seconds": 120,
    "metadata": {
      "level": 3,
      "accuracy": 0.85,
      "mistakes": 2
    },
    "created_at": "2024-01-15T11:00:00.000Z"
  }
]
```

### Get Game Statistics

```bash
curl -X GET "http://localhost:3000/api/games/stats?gameType=pattern_memory" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

Response:
```json
[
  {
    "game_type": "pattern_memory",
    "plays": 15,
    "best_score": 950,
    "avg_score": 780.5
  }
]
```

## User Profile & Settings

### Get Profile

```bash
curl -X GET http://localhost:3000/api/user/profile \
  -H "Authorization: Bearer YOUR_TOKEN"
```

Response:
```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "email": "user@example.com",
  "is_guest": false,
  "created_at": "2024-01-10T12:00:00.000Z"
}
```

### Get Settings

```bash
curl -X GET http://localhost:3000/api/user/settings \
  -H "Authorization: Bearer YOUR_TOKEN"
```

Response:
```json
{
  "user_id": "550e8400-e29b-41d4-a716-446655440000",
  "consent_analytics": true,
  "consent_notifications": true,
  "consent_timestamp": "2024-01-10T12:05:00.000Z",
  "theme": "dark",
  "notifications_enabled": true,
  "created_at": "2024-01-10T12:00:00.000Z",
  "updated_at": "2024-01-15T10:00:00.000Z"
}
```

### Update Settings

```bash
curl -X PUT http://localhost:3000/api/user/settings \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "consentAnalytics": true,
    "consentNotifications": true,
    "theme": "dark",
    "notificationsEnabled": true
  }'
```

### Export All Data

```bash
curl -X GET http://localhost:3000/api/user/export \
  -H "Authorization: Bearer YOUR_TOKEN" \
  > my-mindforge-data.json
```

Response structure:
```json
{
  "user": { "id": "...", "email": "..." },
  "settings": { "consent_analytics": true, ... },
  "moodEntries": [...],
  "sleepEntries": [...],
  "sessionLogs": [...],
  "gameScores": [...],
  "checklistItems": [...],
  "exportedAt": "2024-01-15T12:00:00.000Z"
}
```

### Delete Account

```bash
curl -X DELETE http://localhost:3000/api/user/account \
  -H "Authorization: Bearer YOUR_TOKEN"
```

Response:
```json
{
  "message": "Account deleted successfully"
}
```

### Emergency Contacts

#### Get Emergency Contacts

```bash
curl -X GET http://localhost:3000/api/user/emergency-contacts \
  -H "Authorization: Bearer YOUR_TOKEN"
```

Response:
```json
[
  {
    "id": "aa0e8400-e29b-41d4-a716-446655440000",
    "name": "John Doe",
    "phone": "+1234567890",
    "createdAt": "2024-01-10T12:00:00.000Z"
  }
]
```

#### Add Emergency Contact

```bash
curl -X POST http://localhost:3000/api/user/emergency-contacts \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Jane Smith",
    "phone": "+1987654321"
  }'
```

## Complete User Journey Example

```bash
# 1. Register
TOKEN=$(curl -s -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"Test123!"}' \
  | jq -r '.token')

# 2. Update consent settings
curl -X PUT http://localhost:3000/api/user/settings \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"consentAnalytics":true,"consentNotifications":true}'

# 3. Log mood
curl -X POST http://localhost:3000/api/mood \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"moodLevel":4,"tags":["happy"],"note":"Great day!"}'

# 4. Complete a session
curl -X POST http://localhost:3000/api/sessions/log \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"sessionId":"550e8400-e29b-41d4-a716-446655440001","durationCompleted":300,"completed":true}'

# 5. Play a game
curl -X POST http://localhost:3000/api/games/score \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"gameType":"pattern_memory","score":800,"durationSeconds":90}'

# 6. Log sleep
curl -X POST http://localhost:3000/api/sleep \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"sleepDate":"2024-01-15","quality":4,"hours":7.5}'

# 7. Export all data
curl -X GET http://localhost:3000/api/user/export \
  -H "Authorization: Bearer $TOKEN" \
  > export.json
```

## Error Responses

### 400 Bad Request
```json
{
  "error": "Valid mood level (1-5) required"
}
```

### 401 Unauthorized
```json
{
  "error": "Authentication required"
}
```

### 404 Not Found
```json
{
  "error": "User not found"
}
```

### 409 Conflict
```json
{
  "error": "Email already registered"
}
```

### 500 Internal Server Error
```json
{
  "error": "Failed to create mood entry"
}
```

## Rate Limiting

Default: 100 requests per 15 minutes per IP

When exceeded:
```json
{
  "error": "Too many requests"
}
```

## Health Check

```bash
curl http://localhost:3000/api/health
```

Response:
```json
{
  "status": "ok"
}
```
