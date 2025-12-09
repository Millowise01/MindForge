import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';
import '../models/user.dart';

class ApiService {
  static String? _token;

  static Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  static bool hasToken() => _token != null && _token!.isNotEmpty;

  static Future<void> saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  static Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  static Map<String, String> _headers() => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  // Auth
  static Future<Map<String, dynamic>> register(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.apiBaseUrl}/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        await saveToken(data['token']);
        return data;
      }
      final error = jsonDecode(response.body)['error'] ?? 'Registration failed';
      throw Exception(error);
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Connection timeout - check if backend is running');
      }
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.apiBaseUrl}/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await saveToken(data['token']);
        return data;
      }
      final error = jsonDecode(response.body)['error'] ?? 'Login failed';
      throw Exception(error);
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Connection timeout - check if backend is running');
      }
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  static Future<Map<String, dynamic>> guestLogin() async {
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.apiBaseUrl}/auth/guest'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        await saveToken(data['token']);
        return data;
      }
      throw Exception('Guest login failed');
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Cannot connect to server. Make sure backend is running on http://localhost:3000');
      }
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // Mood
  static Future<MoodEntry> createMoodEntry(MoodEntry entry) async {
    final response = await http.post(
      Uri.parse('${AppConstants.apiBaseUrl}/mood'),
      headers: _headers(),
      body: jsonEncode(entry.toJson()),
    );
    if (response.statusCode == 201) {
      return MoodEntry.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to create mood entry');
  }

  static Future<List<MoodEntry>> getMoodEntries({int limit = 30}) async {
    final response = await http.get(
      Uri.parse('${AppConstants.apiBaseUrl}/mood?limit=$limit'),
      headers: _headers(),
    );
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => MoodEntry.fromJson(json)).toList();
    }
    throw Exception('Failed to fetch mood entries');
  }

  static Future<List<Map<String, dynamic>>> getMoodTrends({int days = 7}) async {
    final response = await http.get(
      Uri.parse('${AppConstants.apiBaseUrl}/mood/trends?days=$days'),
      headers: _headers(),
    );
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    }
    throw Exception('Failed to fetch mood trends');
  }

  // Sleep
  static Future<SleepEntry> createSleepEntry(SleepEntry entry) async {
    final response = await http.post(
      Uri.parse('${AppConstants.apiBaseUrl}/sleep'),
      headers: _headers(),
      body: jsonEncode(entry.toJson()),
    );
    if (response.statusCode == 201) {
      return SleepEntry.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to create sleep entry');
  }

  static Future<List<SleepEntry>> getSleepEntries({int limit = 30}) async {
    final response = await http.get(
      Uri.parse('${AppConstants.apiBaseUrl}/sleep?limit=$limit'),
      headers: _headers(),
    );
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => SleepEntry.fromJson(json)).toList();
    }
    throw Exception('Failed to fetch sleep entries');
  }

  // Sessions
  static Future<List<Session>> getSessions({String? category}) async {
    final url = category != null
        ? '${AppConstants.apiBaseUrl}/sessions?category=$category'
        : '${AppConstants.apiBaseUrl}/sessions';
    final response = await http.get(Uri.parse(url), headers: _headers());
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => Session.fromJson(json)).toList();
    }
    throw Exception('Failed to fetch sessions');
  }

  static Future<void> logSession(String sessionId, int duration, bool completed) async {
    final response = await http.post(
      Uri.parse('${AppConstants.apiBaseUrl}/sessions/log'),
      headers: _headers(),
      body: jsonEncode({
        'sessionId': sessionId,
        'durationCompleted': duration,
        'completed': completed,
      }),
    );
    if (response.statusCode != 201) {
      throw Exception('Failed to log session');
    }
  }

  static Future<void> toggleFavorite(String sessionId) async {
    final response = await http.post(
      Uri.parse('${AppConstants.apiBaseUrl}/sessions/favorite'),
      headers: _headers(),
      body: jsonEncode({'sessionId': sessionId}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to toggle favorite');
    }
  }

  // Games
  static Future<void> saveGameScore(GameScore score) async {
    final response = await http.post(
      Uri.parse('${AppConstants.apiBaseUrl}/games/score'),
      headers: _headers(),
      body: jsonEncode(score.toJson()),
    );
    if (response.statusCode != 201) {
      throw Exception('Failed to save game score');
    }
  }

  static Future<List<GameScore>> getGameScores({String? gameType, int limit = 30}) async {
    final url = gameType != null
        ? '${AppConstants.apiBaseUrl}/games/scores?gameType=$gameType&limit=$limit'
        : '${AppConstants.apiBaseUrl}/games/scores?limit=$limit';
    final response = await http.get(Uri.parse(url), headers: _headers());
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => GameScore.fromJson(json)).toList();
    }
    throw Exception('Failed to fetch game scores');
  }

  // User
  static Future<Map<String, dynamic>> getSettings() async {
    final response = await http.get(
      Uri.parse('${AppConstants.apiBaseUrl}/user/settings'),
      headers: _headers(),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to fetch settings');
  }

  static Future<void> updateSettings(Map<String, dynamic> settings) async {
    final response = await http.put(
      Uri.parse('${AppConstants.apiBaseUrl}/user/settings'),
      headers: _headers(),
      body: jsonEncode(settings),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update settings');
    }
  }

  static Future<Map<String, dynamic>> exportData() async {
    final response = await http.get(
      Uri.parse('${AppConstants.apiBaseUrl}/user/export'),
      headers: _headers(),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to export data');
  }

  static Future<void> deleteAccount() async {
    final response = await http.delete(
      Uri.parse('${AppConstants.apiBaseUrl}/user/account'),
      headers: _headers(),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to delete account');
    }
  }
}
