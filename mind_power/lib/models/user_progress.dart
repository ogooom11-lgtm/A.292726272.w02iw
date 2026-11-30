class ExerciseProgress {
  int level;
  int consecutiveHigh;
  int consecutiveLow;
  int totalRounds;
  int totalCorrect;
  int totalQuestions;
  double bestAccuracy;
  int bestTimeMs;

  ExerciseProgress({
    this.level = 1,
    this.consecutiveHigh = 0,
    this.consecutiveLow = 0,
    this.totalRounds = 0,
    this.totalCorrect = 0,
    this.totalQuestions = 0,
    this.bestAccuracy = 0.0,
    this.bestTimeMs = 0,
  });

  double get accuracy =>
      totalQuestions == 0 ? 0.0 : totalCorrect / totalQuestions;

  Map<String, dynamic> toJson() => {
        'level': level,
        'consecutiveHigh': consecutiveHigh,
        'consecutiveLow': consecutiveLow,
        'totalRounds': totalRounds,
        'totalCorrect': totalCorrect,
        'totalQuestions': totalQuestions,
        'bestAccuracy': bestAccuracy,
        'bestTimeMs': bestTimeMs,
      };

  factory ExerciseProgress.fromJson(Map<String, dynamic> j) => ExerciseProgress(
        level: (j['level'] as num?)?.toInt() ?? 1,
        consecutiveHigh: (j['consecutiveHigh'] as num?)?.toInt() ?? 0,
        consecutiveLow: (j['consecutiveLow'] as num?)?.toInt() ?? 0,
        totalRounds: (j['totalRounds'] as num?)?.toInt() ?? 0,
        totalCorrect: (j['totalCorrect'] as num?)?.toInt() ?? 0,
        totalQuestions: (j['totalQuestions'] as num?)?.toInt() ?? 0,
        bestAccuracy: (j['bestAccuracy'] as num?)?.toDouble() ?? 0.0,
        bestTimeMs: (j['bestTimeMs'] as num?)?.toInt() ?? 0,
      );
}

/// سجل جلسة يومية (للإحصائيات الأسبوعية).
class SessionRecord {
  final String dayKey; // yyyy-MM-dd
  int seconds;
  double avgAccuracy;

  SessionRecord({required this.dayKey, required this.seconds, required this.avgAccuracy});

  Map<String, dynamic> toJson() => {
        'dayKey': dayKey,
        'seconds': seconds,
        'avgAccuracy': avgAccuracy,
      };

  factory SessionRecord.fromJson(Map<String, dynamic> j) => SessionRecord(
        dayKey: j['dayKey'] as String,
        seconds: (j['seconds'] as num).toInt(),
        avgAccuracy: (j['avgAccuracy'] as num).toDouble(),
      );
}

class UserProgress {
  final Map<String, ExerciseProgress> exercises;
  final List<SessionRecord> sessions;
  int totalSeconds;

  UserProgress({
    required this.exercises,
    required this.sessions,
    this.totalSeconds = 0,
  });

  factory UserProgress.create() =>
      UserProgress(exercises: {}, sessions: [], totalSeconds: 0);

  ExerciseProgress progressFor(String key) {
    return exercises.putIfAbsent(key, () => ExerciseProgress());
  }

  ExerciseProgress? progressOf(String key) => exercises[key];

  int get trainingDays => sessions.map((s) => s.dayKey).toSet().length;

  Map<String, dynamic> toJson() => {
        'exercises': exercises.map((k, v) => MapEntry(k, v.toJson())),
        'sessions': sessions.map((s) => s.toJson()).toList(),
        'totalSeconds': totalSeconds,
      };

  factory UserProgress.fromJson(Map<String, dynamic> j) {
    final map = Map<String, ExerciseProgress>();
    final ex = j['exercises'] as Map<String, dynamic>?;
    if (ex != null) {
      for (final entry in ex.entries) {
        map[entry.key] =
            ExerciseProgress.fromJson(Map<String, dynamic>.from(entry.value as Map));
      }
    }
    final list = j['sessions'] as List?;
    final sessions = <SessionRecord>[];
    if (list != null) {
      for (final item in list) {
        sessions.add(SessionRecord.fromJson(Map<String, dynamic>.from(item as Map)));
      }
    }
    return UserProgress(
      exercises: map,
      sessions: sessions,
      totalSeconds: (j['totalSeconds'] as num?)?.toInt() ?? 0,
    );
  }

  void clear() {
    exercises.clear();
    sessions.clear();
    totalSeconds = 0;
  }
}
