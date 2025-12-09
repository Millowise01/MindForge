import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';

class StorageService {
  static const _secureStorage = FlutterSecureStorage();

  // Onboarding
  static Future<void> setOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_complete', true);
  }

  static Future<bool> isOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('onboarding_complete') ?? false;
  }

  // Offline mood entries
  static Future<void> saveMoodOffline(MoodEntry entry) async {
    final prefs = await SharedPreferences.getInstance();
    final entries = prefs.getStringList('offline_moods') ?? [];
    entries.add(jsonEncode(entry.toJson()));
    await prefs.setStringList('offline_moods', entries);
  }

  static Future<List<MoodEntry>> getOfflineMoods() async {
    final prefs = await SharedPreferences.getInstance();
    final entries = prefs.getStringList('offline_moods') ?? [];
    return entries.map((e) => MoodEntry.fromJson(jsonDecode(e))).toList();
  }

  static Future<void> clearOfflineMoods() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('offline_moods');
  }

  // Offline sleep entries
  static Future<void> saveSleepOffline(SleepEntry entry) async {
    final prefs = await SharedPreferences.getInstance();
    final entries = prefs.getStringList('offline_sleep') ?? [];
    entries.add(jsonEncode(entry.toJson()));
    await prefs.setStringList('offline_sleep', entries);
  }

  static Future<List<SleepEntry>> getOfflineSleep() async {
    final prefs = await SharedPreferences.getInstance();
    final entries = prefs.getStringList('offline_sleep') ?? [];
    return entries.map((e) => SleepEntry.fromJson(jsonDecode(e))).toList();
  }

  static Future<void> clearOfflineSleep() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('offline_sleep');
  }

  // Offline game scores
  static Future<void> saveGameScoreOffline(GameScore score) async {
    final prefs = await SharedPreferences.getInstance();
    final scores = prefs.getStringList('offline_games') ?? [];
    scores.add(jsonEncode(score.toJson()));
    await prefs.setStringList('offline_games', scores);
  }

  static Future<List<GameScore>> getOfflineGameScores() async {
    final prefs = await SharedPreferences.getInstance();
    final scores = prefs.getStringList('offline_games') ?? [];
    return scores.map((s) => GameScore.fromJson(jsonDecode(s))).toList();
  }

  static Future<void> clearOfflineGameScores() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('offline_games');
  }

  // Secure storage for sensitive data
  static Future<void> saveSecureNote(String key, String note) async {
    await _secureStorage.write(key: key, value: note);
  }

  static Future<String?> getSecureNote(String key) async {
    return await _secureStorage.read(key: key);
  }

  static Future<void> deleteSecureNote(String key) async {
    await _secureStorage.delete(key: key);
  }
}
