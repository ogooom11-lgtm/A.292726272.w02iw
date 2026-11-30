class TrainingResult {
  final String exerciseKey;
  final int level;
  final int correct;
  final int total;
  final int timeMs;
  final int errors;
  final int skipped;
  final DateTime date;

  const TrainingResult({
    required this.exerciseKey,
    required this.level,
    required this.correct,
    required this.total,
    required this.timeMs,
    required this.errors,
    required this.skipped,
    required this.date,
  });

  double get accuracy => total == 0 ? 0.0 : correct / total;

  Map<String, dynamic> toJson() => {
        'exerciseKey': exerciseKey,
        'level': level,
        'correct': correct,
        'total': total,
        'timeMs': timeMs,
        'errors': errors,
        'skipped': skipped,
        'date': date.toIso8601String(),
      };

  factory TrainingResult.fromJson(Map<String, dynamic> j) => TrainingResult(
        exerciseKey: j['exerciseKey'] as String,
        level: (j['level'] as num).toInt(),
        correct: (j['correct'] as num).toInt(),
        total: (j['total'] as num).toInt(),
        timeMs: (j['timeMs'] as num).toInt(),
        errors: (j['errors'] as num).toInt(),
        skipped: (j['skipped'] as num).toInt(),
        date: DateTime.parse(j['date'] as String),
      );
}
