# MindForge

Mental health and cognitive training platform built for cross-platform deployment.

## Mission

Enable users to reduce anxiety, improve sleep, and boost cognition through evidence-based tools and tracking.

## Target Users

- Students managing academic stress
- Working professionals seeking work-life balance
- Creatives optimizing focus and flow
- Older adults maintaining cognitive health

## Core Features

### Mood Tracking
- 5-level mood scale with tags
- Private encrypted journal entries
- Trend visualization over time

### Sleep Tools
- Sleep quality and duration logging
- Wind-down checklist
- Ambient sound player
- Sleep trend analysis

### Guided Sessions
- Breathing exercises
- Meditation practices
- Focus training
- Stress relief techniques
- Customizable duration (1, 5, 10 minutes)

### Cognitive Training
- Pattern memory game (3×3 grid)
- Score tracking and progress
- Performance analytics

### Privacy & Safety
- Minimal PII collection
- AES-256-GCM encryption for sensitive data
- Complete data export (JSON)
- One-click account deletion
- Emergency resources access
- Crisis routing support

## Project Structure

```
MindForge/
├── backend/              # Node.js + Express + PostgreSQL API
│   ├── src/
│   │   ├── controllers/  # Business logic
│   │   ├── routes/       # API endpoints
│   │   ├── middleware/   # Auth, validation
│   │   ├── db/           # Database schema & migrations
│   │   ├── utils/        # Crypto, analytics
│   │   └── tests/        # Unit tests
│   ├── package.json
│   └── README.md         # Backend documentation
├── mobile/               # Flutter cross-platform app
│   ├── lib/
│   │   ├── screens/      # UI screens
│   │   ├── services/     # API & storage
│   │   ├── models/       # Data models
│   │   └── utils/        # Constants
│   ├── pubspec.yaml
│   └── README.md         # Mobile app documentation
├── API_EXAMPLES.md       # Complete API usage guide
├── DEPLOYMENT.md         # Production deployment guide
├── MOBILE_ACCEPTANCE_CHECKLIST.md  # Mobile app verification
└── README.md             # This file
```

## Quick Start

### Backend Setup

```bash
cd backend
npm install
cp .env.example .env
# Edit .env with your configuration
npm run migrate
npm run dev
```

Server runs on `http://localhost:3000`

See [backend/README.md](backend/README.md) for detailed setup instructions.

### Mobile App Setup

```bash
cd mobile
flutter pub get
# Update API endpoint in lib/utils/constants.dart
flutter run
```

See [mobile/README.md](mobile/README.md) for detailed setup instructions.

## Documentation

- **[Backend API Documentation](backend/README.md)** - Complete API reference
- **[Mobile App Documentation](mobile/README.md)** - Flutter app setup and features
- **[API Usage Examples](API_EXAMPLES.md)** - Request/response examples for all endpoints
- **[Deployment Guide](DEPLOYMENT.md)** - Production deployment instructions
- **[Mobile Acceptance Checklist](MOBILE_ACCEPTANCE_CHECKLIST.md)** - Mobile app verification

## Technology Stack

### Backend
- **Runtime**: Node.js 18+
- **Framework**: Express.js
- **Database**: PostgreSQL 14+
- **Authentication**: JWT + bcrypt
- **Encryption**: AES-256-GCM (crypto)
- **Analytics**: Mixpanel
- **Security**: Helmet, CORS, rate limiting

### Mobile
- **Framework**: Flutter 3.0+
- **Language**: Dart 3.0+
- **Platforms**: Android, iOS, Web
- **State Management**: Provider
- **Storage**: SharedPreferences, FlutterSecureStorage
- **HTTP**: http package
- **Charts**: fl_chart

### Database Schema
- Users (auth & profiles)
- Mood entries (encrypted notes)
- Sleep entries (encrypted notes)
- Sessions (content library)
- Session logs (completion history)
- Game scores (cognitive performance)
- Favorites (user preferences)
- Checklist items (sleep routines)
- Emergency contacts (encrypted)
- Settings (consent & preferences)
- Audit logs (compliance)

## Security Features

1. **Encryption at Rest**: Sensitive fields encrypted with AES-256-GCM
2. **Encryption in Transit**: HTTPS enforced in production
3. **Authentication**: JWT tokens with configurable expiration
4. **Rate Limiting**: 100 requests per 15 minutes per IP
5. **Security Headers**: Helmet middleware protection
6. **CORS**: Configurable origin restrictions
7. **Audit Trail**: All critical operations logged
8. **Password Hashing**: bcrypt with salt rounds

## Privacy Compliance

- **GDPR Ready**: Data export and deletion endpoints
- **Consent Tracking**: Explicit consent for analytics and notifications
- **Data Minimization**: Only essential PII collected
- **Audit Logs**: Complete operation history
- **Soft Deletion**: 30-day grace period before permanent deletion

## Analytics Events

Tracked via Mixpanel (with user consent):
- `app_open` - User authentication
- `onboarding_complete` - First-time setup
- `mood_submitted` - Mood entry created
- `session_started` - Session playback initiated
- `session_completed` - Session finished
- `game_started` - Game initiated
- `game_completed` - Game finished with score
- `sleep_entry_saved` - Sleep data logged

## API Endpoints

### Authentication
- `POST /api/auth/register` - Email registration
- `POST /api/auth/login` - Email login
- `POST /api/auth/guest` - Guest mode
- `POST /api/auth/oauth` - OAuth callback (Google/Apple)

### Mood Tracking
- `POST /api/mood` - Create mood entry
- `GET /api/mood` - Get mood history
- `GET /api/mood/trends` - Get mood trends

### Sleep Tracking
- `POST /api/sleep` - Log sleep entry
- `GET /api/sleep` - Get sleep history
- `GET /api/sleep/trends` - Get sleep trends

### Guided Sessions
- `GET /api/sessions` - List all sessions
- `POST /api/sessions/log` - Log session completion
- `GET /api/sessions/history` - Get session history
- `POST /api/sessions/favorite` - Toggle favorite
- `GET /api/sessions/favorites` - Get favorites

### Cognitive Games
- `POST /api/games/score` - Save game score
- `GET /api/games/scores` - Get score history
- `GET /api/games/stats` - Get performance stats

### User Management
- `GET /api/user/profile` - Get user profile
- `GET /api/user/settings` - Get settings
- `PUT /api/user/settings` - Update settings
- `GET /api/user/export` - Export all data
- `DELETE /api/user/account` - Delete account
- `GET /api/user/emergency-contacts` - Get emergency contacts
- `POST /api/user/emergency-contacts` - Add emergency contact

See [API_EXAMPLES.md](API_EXAMPLES.md) for complete request/response examples.

## Development Roadmap

### Phase 1: Core Backend ✓
- [x] Authentication system
- [x] Database schema
- [x] Core CRUD endpoints
- [x] Encryption implementation
- [x] Analytics integration
- [x] Data export/deletion

### Phase 2: Mobile App ✓
- [x] Flutter setup
- [x] Authentication flows (email, guest, OAuth-ready)
- [x] Home dashboard
- [x] Mood tracking UI
- [x] Session player
- [x] Cognitive game
- [x] Sleep tools
- [x] Profile & settings
- [x] Offline sync
- [x] Dark mode

### Phase 3: Enhancement (Next)
- [ ] OAuth platform configuration
- [ ] Push notifications
- [ ] Trend visualizations
- [ ] Audio content library
- [ ] Content management system
- [ ] Admin dashboard
- [ ] A/B testing framework
- [ ] App store deployment

## Testing

```bash
cd backend
npm test
```

Current test coverage:
- Authentication (JWT, bcrypt)
- Encryption (AES-256-GCM)
- Core business logic

## Contributing

1. Follow existing code structure
2. Write tests for new features
3. Update documentation
4. Ensure security best practices
5. Test encryption/decryption flows

## License

Proprietary - All rights reserved

## Support

For technical questions or issues:
1. Check documentation in `/backend/README.md`
2. Review API examples in `/API_EXAMPLES.md`
3. Consult deployment guide in `/DEPLOYMENT.md`

---

**Built with security, privacy, and user wellbeing as core principles.**
