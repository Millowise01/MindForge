class AppConstants {
  // For web/Chrome use localhost, for Android emulator use 10.0.2.2
  static const String apiBaseUrl = 'http://localhost:3000/api';
  static const String appName = 'MindForge';
  
  // Spacing
  static const double spacing4 = 4.0;
  static const double spacing8 = 8.0;
  static const double spacing12 = 12.0;
  static const double spacing16 = 16.0;
  static const double spacing24 = 24.0;
  static const double spacing32 = 32.0;
  
  // Tap targets
  static const double minTapTarget = 44.0;
  
  // Crisis resources
  static const String crisisHotline = '988';
  static const String crisisText = 'Text HOME to 741741';
}

class MoodLevel {
  static const int veryBad = 1;
  static const int bad = 2;
  static const int neutral = 3;
  static const int good = 4;
  static const int veryGood = 5;
  
  static String emoji(int level) {
    switch (level) {
      case 1: return '😢';
      case 2: return '😕';
      case 3: return '😐';
      case 4: return '🙂';
      case 5: return '😄';
      default: return '😐';
    }
  }
}
