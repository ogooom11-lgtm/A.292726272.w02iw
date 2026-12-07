import '../models/training_result.dart';
import '../models/user_progress.dart';
import '../utils/app_constants.dart';
import 'adaptive_difficulty.dart';
import 'local_storage.dart';

/// المحرك الموحّد لحفظ نتائج الجولات وتحديث مستوى الصعوبة.
class TrainingEngine {
  /// يسجل نتيجة جولة تدريب ويحدّث التكيُف والسجل المحلي.
  static Future<({TrainingResult result, int levelBefore, int levelAfter})>
      recordResult(
    String exerciseKey,
    int correct,
    int total,
    int timeMs,
    int errors, {
    int skipped = 0,
  }) async {
    final progress = await LocalStorage.loadProgress();
    final ep = progress.progressFor(exerciseKey);
    final levelBefore = ep.level;

    ep.totalRounds++;
    ep.totalQuestions += total;
    ep.totalCorrect += correct;
    final accuracy = total == 0 ? 0.0 : correct / total;

    if (accuracy > ep.bestAccuracy) ep.bestAccuracy = accuracy;
    if (timeMs > 0 && (ep.bestTimeMs == 0 || timeMs < ep.bestTimeMs)) {
      ep.bestTimeMs = timeMs;
    }

    final adjusted = AdaptiveDifficulty.apply(
      accuracy,
      ep.level,
      ep.consecutiveHigh,
      ep.consecutiveLow,
    );
    ep.level = adjusted[0];
    ep.consecutiveHigh = adjusted[1];
    ep.consecutiveLow = adjusted[2];

    final now = DateTime.now();
    final record = TrainingResult(
      exerciseKey: exerciseKey,
      level: ep.level,
      correct: correct,
      total: total,
      timeMs: timeMs,
      errors: errors,
      skipped: skipped,
      date: now,
    );

    final dayKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    // جلسة واحدة لكل تدريب: تُحفظ في السجل ومعها وقتها ودقتها.
    final sessionSeconds = (timeMs / 1000).ceil().clamp(1, 60 * 30);
    progress.sessions.add(
      SessionRecord(dayKey: dayKey, seconds: sessionSeconds, avgAccuracy: accuracy),
    );
    progress.totalSeconds += sessionSeconds;

    await LocalStorage.saveProgress(progress);
    return (result: record, levelBefore: levelBefore, levelAfter: ep.level);
  }

  /// معلومات لقطة الإحصائيات لنوع تمرين.
  static ({int level, double accuracy, int rounds, int bestTimeMs, double bestAccuracy})
      summaryOf(UserProgress progress, String exerciseKey) {
    final ep = progress.progressOf(exerciseKey);
    return (
      level: ep?.level ?? 1,
      accuracy: ep?.accuracy ?? 0.0,
      rounds: ep?.totalRounds ?? 0,
      bestTimeMs: ep?.bestTimeMs ?? 0,
      bestAccuracy: ep?.bestAccuracy ?? 0.0,
    );
  }
}
