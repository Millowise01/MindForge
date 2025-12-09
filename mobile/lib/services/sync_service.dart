import 'api_service.dart';
import 'storage_service.dart';

class SyncService {
  static Future<void> syncOfflineData() async {
    try {
      // Sync mood entries
      final moods = await StorageService.getOfflineMoods();
      for (var mood in moods) {
        try {
          await ApiService.createMoodEntry(mood);
        } catch (e) {
          // Skip failed entries
        }
      }
      if (moods.isNotEmpty) await StorageService.clearOfflineMoods();

      // Sync sleep entries
      final sleep = await StorageService.getOfflineSleep();
      for (var entry in sleep) {
        try {
          await ApiService.createSleepEntry(entry);
        } catch (e) {
          // Skip failed entries
        }
      }
      if (sleep.isNotEmpty) await StorageService.clearOfflineSleep();

      // Sync game scores
      final games = await StorageService.getOfflineGameScores();
      for (var score in games) {
        try {
          await ApiService.saveGameScore(score);
        } catch (e) {
          // Skip failed entries
        }
      }
      if (games.isNotEmpty) await StorageService.clearOfflineGameScores();
    } catch (e) {
      // Sync will retry on next app open
    }
  }
}
