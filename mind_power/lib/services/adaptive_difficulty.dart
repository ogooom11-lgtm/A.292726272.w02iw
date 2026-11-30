import '../utils/app_constants.dart';

/// محرك التكيف التلقائي للصعوبة.
///
/// لكل نوع تمرين مستوى صعوبة مستقل. القواعد الأولية (قابلة للضبط):
/// - رفع المستوى خطوة عند تحقيق دقة 85% أو أكثر في ثلاث جولات متتالية.
/// - خفض المستوى خطوة عند انخفاض الدقة عن 60% في جولتين.
/// - تثبيت المستوى عند تذبذب الأداء.
/// لا تعتمد المقارنة إلا على أداء المستخدم السابق في النوع نفسه.
class AdaptiveDifficulty {
  static const double upThreshold = 0.85;
  static const double downThreshold = 0.60;
  static const int upRounds = 3;
  static const int downRounds = 2;

  /// تطبق القواعد وتعيد [المستوى الجديد, عداد الارتفاع, عداد الانخفاض].
  static List<int> apply(double accuracy, int level, int consecutiveHigh, int consecutiveLow) {
    if (accuracy >= upThreshold) {
      consecutiveHigh++;
      if (consecutiveHigh >= upRounds) {
        return [clampLevel(level + 1), 0, 0];
      }
      return [level, consecutiveHigh, 0];
    }
    if (accuracy < downThreshold) {
      consecutiveLow++;
      if (consecutiveLow >= downRounds) {
        return [clampLevel(level - 1), 0, 0];
      }
      return [level, 0, consecutiveLow];
    }
    // أداء متذبذب → تثبيت المستوى.
    return [level, 0, 0];
  }
}
