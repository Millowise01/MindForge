class User {
  final String id;
  final String? email;
  final bool isGuest;

  User({required this.id, this.email, this.isGuest = false});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      isGuest: json['isGuest'] ?? json['is_guest'] ?? false,
    );
  }
}

class MoodEntry {
  final String? id;
  final int moodLevel;
  final List<String> tags;
  final String? note;
  final DateTime? createdAt;

  MoodEntry({
    this.id,
    required this.moodLevel,
    this.tags = const [],
    this.note,
    this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'moodLevel': moodLevel,
    'tags': tags,
    'note': note,
  };

  factory MoodEntry.fromJson(Map<String, dynamic> json) {
    return MoodEntry(
      id: json['id'],
      moodLevel: json['moodLevel'] ?? json['mood_level'],
      tags: List<String>.from(json['tags'] ?? []),
      note: json['note'],
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }
}

class SleepEntry {
  final String? id;
  final DateTime sleepDate;
  final int? quality;
  final double? hours;
  final String? notes;

  SleepEntry({
    this.id,
    required this.sleepDate,
    this.quality,
    this.hours,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
    'sleepDate': sleepDate.toIso8601String().split('T')[0],
    'quality': quality,
    'hours': hours,
    'notes': notes,
  };

  factory SleepEntry.fromJson(Map<String, dynamic> json) {
    return SleepEntry(
      id: json['id'],
      sleepDate: DateTime.parse(json['sleepDate'] ?? json['sleep_date']),
      quality: json['quality'],
      hours: json['hours']?.toDouble(),
      notes: json['notes'],
    );
  }
}

class Session {
  final String id;
  final String title;
  final String? description;
  final int durationMinutes;
  final String? category;
  final String? audioUrl;

  Session({
    required this.id,
    required this.title,
    this.description,
    required this.durationMinutes,
    this.category,
    this.audioUrl,
  });

  factory Session.fromJson(Map<String, dynamic> json) {
    return Session(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      durationMinutes: json['duration_minutes'] ?? json['durationMinutes'],
      category: json['category'],
      audioUrl: json['audio_url'] ?? json['audioUrl'],
    );
  }
}

class GameScore {
  final String? id;
  final String gameType;
  final int score;
  final int? durationSeconds;
  final Map<String, dynamic>? metadata;

  GameScore({
    this.id,
    required this.gameType,
    required this.score,
    this.durationSeconds,
    this.metadata,
  });

  Map<String, dynamic> toJson() => {
    'gameType': gameType,
    'score': score,
    'durationSeconds': durationSeconds,
    'metadata': metadata,
  };

  factory GameScore.fromJson(Map<String, dynamic> json) {
    return GameScore(
      id: json['id'],
      gameType: json['gameType'] ?? json['game_type'],
      score: json['score'],
      durationSeconds: json['durationSeconds'] ?? json['duration_seconds'],
      metadata: json['metadata'],
    );
  }
}
