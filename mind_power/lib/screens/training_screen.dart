import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../app/theme_state.dart';
import '../utils/app_constants.dart';
import '../utils/exercise_router.dart';

/// صفحة التدريب: قوائم التمارين حسب الفئة.
class TrainingScreen extends StatelessWidget {
  const TrainingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = themeStateOf(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('التدريب'),
        centerTitle: true,
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'اختر تمريناً لتبدأ جولة قصيرة — المستوى يتكيف مع أدائك',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 18),
            for (final category in ExerciseCategory.values) {
              final exercises = exerciseDefs
                  .where((e) => e.category == category)
                  .toList();
              if (exercises.isEmpty) continue;
              _SectionHeader(category: category, count: exercises.length),
              const SizedBox(height: 12),
              SizedBox(
                height: (exercises.length * 112).toDouble() +
                    (exercises.length - 1) * 14,
                child: Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    for (final def in exercises)
                      _ExerciseCard(
                        def: def,
                        rounds: theme.sessionRounds,
                        onTap: () {
                          final screen = exerciseScreenFor(def.key);
                          if (screen == null) return;
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => screen),
                          );
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
            },
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.category, required this.count});

  final ExerciseCategory category;
  final int count;

  @override
  Widget build(BuildContext context) {
    final accent = accentColorOf(themeStateOf(context).accent);
    return Row(
      children: [
        Icon(category.icon, color: accent, size: 20),
        const SizedBox(width: 8),
        Text(
          '${category.label} ($count)',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const Spacer(),
      ],
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.def,
    required this.rounds,
    required this.onTap,
  });

  final ExerciseDef def;
  final int rounds;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = accentColorOf(themeStateOf(context).accent);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: theme.dividerColor, width: 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(def.icon, color: accent, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(def.label,
                        style: theme.textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(def.description,
                        style: TextStyle(
                            fontSize: 12, color: AppColors.textSecondary)),
                    const SizedBox(height: 8),
                    Text(
                      '$rounds جولة',
                      style: TextStyle(
                          fontSize: 11,
                          color: accent.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
