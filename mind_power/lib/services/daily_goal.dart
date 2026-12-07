import '../models/user_progress.dart';
import 'local_storage.dart';

/// الهدف اليومي وسلسلة الأيام المتواصلة للتدريب.
class DailyGoal {
  static const int defaultMinutes = 15;

  static String todayKey() {
    final d = DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  static int minutesOf(int seconds) => (seconds / 60).round();

  /// حالة الهدف اليومي: الهدف، الزمن المنجز، وهل تحقق الهدف.
  static Future<({int goalMinutes, int doneMinutes, bool reached})> status() async {
    final s = await LocalStorage.loadSettings() ?? {};
    final goal = (s['daily_goal_minutes'] as num?)?.toInt() ?? defaultMinutes;
    final p = await LocalStorage.loadProgress();
    final key = todayKey();
    final seconds = p.sessions
        .where((e) => e.dayKey == key)
        .map((e) => e.seconds)
        .fold(0, (a, b) => a + b);
    return (
      goalMinutes: goal,
      doneMinutes: minutesOf(seconds),
      reached: minutesOf(seconds) >= goal,
    );
  }

  /// عدد الأيام المتواصلة التي دُرّب فيها المستخدم (حتى اليوم أو الأمس).
  static int streak(UserProgress p) {
    final days = p.sessions.map((e) => e.dayKey).toSet();
    if (days.isEmpty) return 0;
    var cursor = DateTime.now();
    // إذا لم يدرّب اليوم، تبدأ السلسلة من الأمس.
    if (!days.contains(_keyOf(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (days.contains(_keyOf(cursor))) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  static String _keyOf(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
