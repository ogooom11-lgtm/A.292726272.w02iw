import 'package:flutter/material.dart';

import '../models/user_progress.dart';
import '../utils/app_constants.dart';

/// تحليل ذكي للأداء: ينتج نصائح مخصّصة من بيانات المستخدم الحقيقية.
class Insights {
  static List<({IconData icon, String title, String text})> of(UserProgress p) {
    final tips = <({IconData icon, String title, String text})>[];
    if (p.exercises.isEmpty) {
      tips.add((
        icon: Icons.touch_app_outlined,
        title: 'ابدأ رحلتك',
        text: 'جرّب تمريناً واحداً اليوم لتبدأ في تجميع الإحصائيات ورفع مستوى الصعوبة تلقائياً.',
      ));
      return tips;
    }

    // أفضل مهارة.
    Entry? best;
    for (final e in p.exercises.entries) {
      final def = exerciseByKey(e.key);
      if (def == null) continue;
      if (best == null || e.value.accuracy > best.value.accuracy) {
        best = Entry(def: def, value: e.value);
      }
    }
    if (best != null && best.value.totalQuestions > 0) {
      tips.add((
        icon: best.def.icon,
        title: 'أفضل مهارة: ${best.def.label}',
        text: 'دقتك ${(best.value.accuracy * 100).toStringAsFixed(0)}% في هذا القسم — استمر عليها لرفع المستوى.',
      ));
    }

    // أضعف مهارة (للتدرّج العادل).
    Entry? weak;
    for (final e in p.exercises.entries) {
      final def = exerciseByKey(e.key);
      if (def == null) continue;
      if (e.value.totalQuestions < 3) continue;
      if (weak == null || e.value.accuracy < weak.value.accuracy) {
        weak = Entry(def: def, value: e.value);
      }
    }
    if (weak != null) {
      tips.add((
        icon: Icons.trending_up_outlined,
        title: 'فرصة للتحسّن: ${weak.def.label}',
        text: 'دقتك الحالية ${(weak.value.accuracy * 100).toStringAsFixed(0)}% — تمرينان إضافيان يرفعان المستوى تدريجياً.',
      ));
    }

    // سرعة المعالجة والاستجابة.
    final reaction = p.progressOf('reaction_tap');
    if (reaction != null && reaction.bestTimeMs > 0) {
      final avg = reaction.bestTimeMs;
      tips.add((
        icon: Icons.bolt_outlined,
        title: 'سرعة الاستجابة',
        text: 'أفضل زمن استجابة سجلته ${_ms(avg)} — حاول الحفاظ على الدقة مع اختصار الزمن.',
      ));
    }

    // انتظام التدريب.
    final days = p.trainingDays;
    if (days >= 3) {
      tips.add((
        icon: Icons.event_available_outlined,
        title: 'أنت منتظم',
        text: 'درّبت في $days أيام مختلفة — الاستمرارية تظهر في تحسن الدقة واستقرار المستوى.',
      ));
    } else {
      tips.add((
        icon: Icons.lightbulb_outline,
        title: 'نصيحة انتظام',
        text: 'درّب يومياً ولو لدقائق قليلة — التكرار اليومي أقوى من الجلسات الطويلة المتقطعة.',
      ));
    }

    // توازن الأقسام.
    var brain = 0;
    var arithmetic = 0;
    var reactionRounds = 0;
    for (final e in p.exercises.entries) {
      final def = exerciseByKey(e.key);
      if (def == null) continue;
      switch (def.category) {
        case ExerciseCategory.brain:
          brain += e.value.totalRounds;
        case ExerciseCategory.arithmetic:
          arithmetic += e.value.totalRounds;
        case ExerciseCategory.reaction:
          reactionRounds += e.value.totalRounds;
        case ExerciseCategory.eye:
          break;
      }
    }
    final total = brain + arithmetic + reactionRounds;
    if (total > 0) {
      final min = total / 3;
      if (brain > min * 2) {
        tips.add((
          icon: Icons.calculate_outlined,
          title: 'وزّع تدريبك',
          text: 'تركز على التمارين العقلية أكثر من الحساب والاستجابة — جرّب قسماً مختلفاً كل يوم.',
        ));
      } else if (arithmetic > min * 2) {
        tips.add((
          icon: Icons.touch_app_outlined,
          title: 'وسّع مهاراتك',
          text: 'الحساب هو نقطة قوتك — اضيف تمارين الذاكرة أو الاستجابة لتوازن التطور.',
        ));
      } else if (reactionRounds > min * 2) {
        tips.add((
          icon: Icons.psychology_outlined,
          title: 'وسّع مهاراتك',
          text: 'الاستجابة هي نقطة قوتك — اضيف تمارين الذاكرة أو الحساب لتوازن التطور.',
        ));
      }
    }

    if (tips.length == 0) {
      tips.add((
        icon: Icons.emoji_events_outlined,
        title: 'استمر بالتدريب',
        text: 'كل جولة تضيف لبيانات دقتك وتوقيت استجابتك وترفع المستوى تدريجياً.',
      ));
    }
    return tips;
  }

  static String _ms(int ms) {
    if (ms < 1000) return '$ms ملي';
    return '${(ms / 1000).toStringAsFixed(2)} ث';
  }
}

class Entry {
  Entry({required this.def, required this.value});
  final ExerciseDef def;
  final ExerciseProgress value;
}
