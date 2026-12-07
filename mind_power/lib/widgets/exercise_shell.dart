import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../app/theme_state.dart';
import '../models/training_result.dart';
import '../services/daily_goal.dart';

/// إطار موحّد لكل صف تدريب: عنوان، مستوى، تقدم الجولة، مؤقّت وأزرار التحكم.
class ExerciseShell extends StatelessWidget {
  const ExerciseShell({
    super.key,
    required this.title,
    required this.level,
    required this.roundText,
    required this.timerText,
    required this.child,
    this.onSkip,
    this.onStop,
  });

  final String title;
  final int level;
  final String roundText;
  final String timerText;
  final Widget child;
  final VoidCallback? onSkip;
  final VoidCallback? onStop;

  @override
  Widget build(BuildContext context) {
    final accent = accentColorOf(themeStateOf(context).accent);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                    color: AppColors.textSecondary,
                  ),
                  Expanded(
                    child: Text(title,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800),
                        textAlign: TextAlign.center),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: accent.withValues(alpha: 0.4)),
                    ),
                    child: Text('مستوى $level',
                        style: TextStyle(
                            color: accent,
                            fontWeight: FontWeight.w700,
                            fontSize: 12)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.cardAlt,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border, width: 1),
                      ),
                      child: Text(roundText,
                          style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.cardAlt,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border, width: 1),
                    ),
                    child: Text('الزمن $timerText',
                        style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary)),
                  ),
                ],
              ),
            ),
            Expanded(child: child),
            if (onSkip != null || onStop != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Row(
                  children: [
                    if (onSkip != null)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: onSkip,
                          style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                  color: AppColors.border, width: 1),
                              minimumSize: const Size.fromHeight(48)),
                          child: const Text('تخطٍ'),
                        ),
                      ),
                    const SizedBox(width: 12),
                    if (onStop != null)
                      Expanded(
                        child: ElevatedButton(
                          onPressed: onStop,
                          style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.danger,
                              foregroundColor: const Color(0xFF1A0808),
                              minimumSize: const Size.fromHeight(48)),
                          child: const Text('إنهاء الجلسة'),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// مربع الإجابة (خيار من متعدد) مع تلوين حسب النتيجة.
class AnswerOption extends StatelessWidget {
  const AnswerOption({
    super.key,
    required this.label,
    required this.onTap,
    this.state = OptionState.idle,
    this.flex = 1,
  });

  final String label;
  final VoidCallback onTap;
  final OptionState state;
  final int flex;

  @override
  Widget build(BuildContext context) {
    final accent = accentColorOf(themeStateOf(context).accent);
    Color? bg;
    Color? fg;
    Color? border;
    switch (state) {
      case OptionState.idle:
        break;
      case OptionState.correct:
        bg = AppColors.success.withValues(alpha: 0.18);
        fg = AppColors.success;
        border = AppColors.success;
        break;
      case OptionState.wrong:
        bg = AppColors.danger.withValues(alpha: 0.16);
        fg = AppColors.danger;
        border = AppColors.danger;
        break;
    }
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: bg ?? AppColors.cardAlt,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border ?? accent.withValues(alpha: 0.35), width: 1.5),
            ),
            child: Center(
              child: Text(label,
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: fg ?? AppColors.textPrimary)),
            ),
          ),
        ),
      ),
    );
  }
}

enum OptionState { idle, correct, wrong }

/// مربع نص للإجابات المكتوبة.
class AnswerField extends StatelessWidget {
  const AnswerField({super.key, required this.controller, this.enabled = true});

  final TextEditingController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final accent = accentColorOf(themeStateOf(context).accent);
    return TextField(
      controller: controller,
      enabled: enabled,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
      decoration: InputDecoration(
        hintText: 'اكتب الإجابة',
        hintStyle: const TextStyle(color: AppColors.textMuted),
        filled: true,
        fillColor: AppColors.cardAlt,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: accent.withValues(alpha: 0.4), width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: accent.withValues(alpha: 0.4), width: 1.5),
        ),
      ),
    );
  }
}

/// مربع نتيجة الجولة: الدقة، الأخطاء، الزمن، وتغيير المستوى.
class ExerciseSummaryDialog extends StatefulWidget {
  const ExerciseSummaryDialog({
    super.key,
    required this.result,
    required this.levelBefore,
    required this.levelAfter,
    required this.title,
    required this.onRetry,
    required this.onClose,
  });

  final TrainingResult result;
  final int levelBefore;
  final int levelAfter;
  final String title;
  final VoidCallback onRetry;
  final VoidCallback onClose;

  @override
  State<ExerciseSummaryDialog> createState() => _ExerciseSummaryDialogState();
}

class _ExerciseSummaryDialogState extends State<ExerciseSummaryDialog> {
  bool _goalReached = false;
  int _goalMinutes = 0;
  int _doneMinutes = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final status = await DailyGoal.status();
    if (mounted) {
      setState(() {
        _goalReached = status.reached;
        _goalMinutes = status.goalMinutes;
        _doneMinutes = status.doneMinutes;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = accentColorOf(themeStateOf(context).accent);
    final result = widget.result;
    final levelBefore = widget.levelBefore;
    final levelAfter = widget.levelAfter;
    final title = widget.title;
    final onRetry = widget.onRetry;
    final onClose = widget.onClose;
    return Dialog(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: accent.withValues(alpha: 0.4))),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.emoji_events_outlined, size: 44, color: accent),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            _stat('الدقة', '${(result.accuracy * 100).toStringAsFixed(0)}%'),
            const SizedBox(height: 8),
            _stat('الإجابات', '${result.correct} / ${result.total}'),
            const SizedBox(height: 8),
            _stat('الأخطاء', '${result.errors}'),
            const SizedBox(height: 8),
            _stat('الزمن', _formatTime(result.timeMs)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                levelAfter == levelBefore
                    ? 'المستوى ثابت: ${levelAfter}'
                    : '${levelAfter > levelBefore ? 'ارتقى' : 'انخفض'} المستوى: ${levelBefore} → ${levelAfter}',
                style: TextStyle(color: accent, fontWeight: FontWeight.w700),
              ),
            ),
            if (_goalReached)
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF34D399).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF34D399).withValues(alpha: 0.4)),
                ),
                child: Text('🎉 وصلت إلى هدف اليوم ($_doneMinutes / $_goalMinutes د)! ممتاز — يمكنك التوقف أو إضافة جلسة أخرى.',
                    style: TextStyle(
                        color: Color(0xFF34D399), fontWeight: FontWeight.w700)),
              ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onClose,
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50)),
                    child: const Text('الرئيسية'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onRetry,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: const Color(0xFF06121F),
                        minimumSize: const Size.fromHeight(50)),
                    child: const Text('إعادة التدريب'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value) => Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: AppColors.textSecondary))),
          Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
        ],
      );
}

String _formatTime(int ms) {
  final s = (ms / 1000).ceil();
  if (s < 60) return '${s} ث';
  return '${s / 60} د';
}
