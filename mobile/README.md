# MindForge Mobile App

Cross-platform mental health and cognitive training app built with Flutter.

## Features

- **Authentication**: Email, OAuth (Google/Apple), Guest mode
- **Onboarding**: 3-screen quick intro
- **Home Dashboard**: Today actions with progress tracking
- **Mood Tracking**: Emoji selector, tags, journal entries, trends
- **Guided Sessions**: Session library with player and timer
- **Cognitive Game**: Pattern memory 3×3 grid with scoring
- **Sleep Tools**: Sleep diary with quality and duration tracking
- **Profile & Settings**: Consent management, data export, account deletion
- **Offline Support**: Local storage with automatic sync
- **Accessibility**: Dark mode, large text, clear contrast
- **Crisis Resources**: Always accessible emergency contacts

## Prerequisites

- Flutter SDK 3.0+
- Dart 3.0+
- Android Studio / Xcode (for mobile)
- Chrome (for web)

## Setup

### 1. Install Dependencies

```bash
cd mobile
flutter pub get
```

### 2. Configure API Endpoint

Edit `lib/utils/constants.dart`:

```dart
static const String apiBaseUrl = 'https://your-api-domain.com/api';
```

For local development:
```dart
static const String apiBaseUrl = 'http://localhost:3000/api';
```

For Android emulator accessing localhost:
```dart
static const String apiBaseUrl = 'http://10.0.2.2:3000/api';
```

### 3. Run the App

```bash
# Run on connected device/emulator
flutter run

# Run on specific platform
flutter run -d chrome        # Web
flutter run -d android       # Android
flutter run -d ios           # iOS
```

## Project Structure

```
lib/
├── main.dart              # App entry point
├── models/                # Data models
│   └── user.dart          # User, MoodEntry, SleepEntry, Session, GameScore
├── screens/               # UI screens
│   ├── auth_screen.dart
│   ├── onboarding_screen.dart
│   ├── home_screen.dart
│   ├── mood_screen.dart
│   ├── sessions_screen.dart
│   ├── session_player_screen.dart
│   ├── game_screen.dart
│   ├── sleep_screen.dart
│   └── profile_screen.dart
├── services/              # Business logic
│   ├── api_service.dart   # Backend API calls
│   ├── storage_service.dart  # Local storage
│   └── sync_service.dart  # Offline sync
└── utils/
    └── constants.dart     # App constants
```

## Key Features Implementation

### Authentication Flow
1. User opens app → Splash screen
2. Check for saved token
3. If no token → Auth screen (email/guest)
4. If token but no onboarding → Onboarding
5. If token + onboarding → Home screen

### Offline Support
- Mood entries saved locally when offline
- Sleep entries saved locally when offline
- Game scores saved locally when offline
- Automatic sync on app open when online
- Encrypted local storage for sensitive data

### Responsive Design
- Base frame: 360×800
- Scalable layouts for tablets
- Minimum tap target: 44×44 px
- Safe padding: 16 px
- Spacing steps: 4/8/12/16/24/32 px

### Accessibility
- Dark mode support (system preference)
- Large text support
- Clear contrast ratios
- Simple navigation patterns
- Screen reader compatible

## API Integration

All API calls in `services/api_service.dart`:

- `register()` - Email registration
- `login()` - Email login
- `guestLogin()` - Guest mode
- `createMoodEntry()` - Save mood
- `getMoodEntries()` - Fetch mood history
- `createSleepEntry()` - Save sleep
- `getSessions()` - Fetch session library
- `logSession()` - Log session completion
- `saveGameScore()` - Save game score
- `getSettings()` - Fetch user settings
- `updateSettings()` - Update consent/preferences
- `exportData()` - Export all user data
- `deleteAccount()` - Delete account

## Building for Production

### Android

```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk

flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

### iOS

```bash
flutter build ios --release
# Open in Xcode for signing and distribution
```

### Web

```bash
flutter build web --release
# Output: build/web/
```

## Configuration

### Android (android/app/build.gradle)

```gradle
android {
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 33
    }
}
```

### iOS (ios/Runner/Info.plist)

Add permissions for notifications, camera (for OAuth):

```xml
<key>NSCameraUsageDescription</key>
<string>Used for profile photo</string>
```

## Testing

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage
```

## Performance Optimization

- Lazy loading for lists
- Image caching
- Minimal rebuilds with const constructors
- Efficient state management
- Debounced API calls

## Security

- Secure token storage (flutter_secure_storage)
- Encrypted local storage for sensitive data
- HTTPS-only API calls in production
- No sensitive data in logs
- Automatic token refresh

## Troubleshooting

### API Connection Issues

1. Check API endpoint in `constants.dart`
2. For Android emulator, use `10.0.2.2` instead of `localhost`
3. Ensure backend is running
4. Check CORS settings on backend

### Build Issues

```bash
# Clean build
flutter clean
flutter pub get
flutter run
```

### OAuth Issues

- Ensure OAuth credentials configured in backend
- Add proper redirect URIs
- Test on physical device (OAuth may not work on emulators)

## Deployment Checklist

- [ ] Update API endpoint to production URL
- [ ] Configure OAuth credentials
- [ ] Test offline sync
- [ ] Test data export/delete
- [ ] Verify crisis resources display
- [ ] Test on multiple screen sizes
- [ ] Test dark mode
- [ ] Test accessibility features
- [ ] Build release versions
- [ ] Submit to app stores

## Support

For issues or questions:
1. Check backend API is running
2. Verify API endpoint configuration
3. Check device/emulator logs
4. Review backend API documentation

---

**Built with Flutter for cross-platform deployment**
