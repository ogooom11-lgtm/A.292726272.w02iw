import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../app/theme_state.dart';
import '../utils/app_constants.dart';

/// بطاقة تقدم مهارة واحدة في الإحصائيات.
class ProgressCard extends StatelessWidget {
  const ProgressCard({
    super.key,
    required this.def,
    required this.level,
    required this.accuracy,
    required this.rounds,
    required this.bestTimeText,
    required this.bestAccuracy,
  });

  final ExerciseDef def;
  final int level;
  final double accuracy;
  final int rounds;
  final String bestTimeText;
  final double bestAccuracy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = accentColorOf(themeStateOf(context).accent);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.dividerColor, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(def.icon, size: 22, color: accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(def.label,
                      style: theme.textTheme.titleSmall),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: accent.withValues(alpha: 0.4)),
                  ),
                  child: Text('المستوى ${level}',
                      style: TextStyle(
                          color: accent,
                          fontWeight: FontWeight.w700,
                          fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('الدقة: ${(accuracy * 100).toStringAsFixed(0)}%',
                style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: accuracy,
                minHeight: 6,
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation(accent),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text('الجولات: ${rounds}', style: theme.textTheme.bodySmall),
                const Spacer(),
                Text(bestTimeText, style: theme.textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'أفضل دقة: ${(bestAccuracy * 100).toStringAsFixed(0)}%',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
