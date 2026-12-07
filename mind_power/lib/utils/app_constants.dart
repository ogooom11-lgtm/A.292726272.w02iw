import 'dart:math';

import 'package:flutter/material.dart';

/// مجموعات التمارين الرئيسية في التطبيق.
enum ExerciseCategory {
  brain(label: 'الذكاء والذاكرة', icon: Icons.psychology_outlined),
  arithmetic(label: 'الحساب الذهني', icon: Icons.calculate_outlined),
  reaction(label: 'سرعة الاستجابة', icon: Icons.flash_on_outlined),
  eye(label: 'الراحة البصرية', icon: Icons.visibility_outlined);

  const ExerciseCategory({required this.label, required this.icon});
  final String label;
  final IconData icon;
}

/// تعريف كل تمرين في التطبيق.
class ExerciseDef {
  const ExerciseDef({
    required this.key,
    required this.category,
    required this.label,
    required this.description,
    required this.icon,
  });

  final String key;
  final ExerciseCategory category;
  final String label;
  final String description;
  final IconData icon;
}

const List<ExerciseDef> exerciseDefs = [
  ExerciseDef(
    key: 'memory_sequence',
    category: ExerciseCategory.brain,
    label: 'الذاكرة قصيرة المدى',
    description: 'تذكّر تسلسل الأرقام أو الألوان أو الأشكال ثم أعده بالترتيب',
    icon: Icons.memory,
  ),
  ExerciseDef(
    key: 'working_memory',
    category: ExerciseCategory.brain,
    label: 'الذاكرة العاملة',
    description: 'احتفظ بمعلومات مؤقتة وعالجهها أثناء حل المهمة',
    icon: Icons.storage_outlined,
  ),
  ExerciseDef(
    key: 'attention',
    category: ExerciseCategory.brain,
    label: 'الانتباه والتركيز',
    description: 'حدد العنصر المستهدف وسط عناصر مشتتة',
    icon: Icons.center_focus_strong_outlined,
  ),
  ExerciseDef(
    key: 'patterns',
    category: ExerciseCategory.brain,
    label: 'التعرف على الأنماط',
    description: 'اكتشاف التسلسل أو الشكل الذي يكمل النمط',
    icon: Icons.data_exploration_outlined,
  ),
  ExerciseDef(
    key: 'logic',
    category: ExerciseCategory.brain,
    label: 'المنطق وحل الألغاز',
    description: 'مسائل استنتاجية تتدرج في الصعوبة',
    icon: Icons.lightbulb_outline,
  ),
  ExerciseDef(
    key: 'processing',
    category: ExerciseCategory.brain,
    label: 'سرعة المعالجة',
    description: 'إجابات سريعة لمهمة قصيرة مع قياس الدقة والزمن',
    icon: Icons.bolt_outlined,
  ),
  ExerciseDef(
    key: 'arithmetic',
    category: ExerciseCategory.arithmetic,
    label: 'الحساب الذهني',
    description: 'جمع وطرح وضرب وقسمة ونسب وكسور وتحديات زمنية',
    icon: Icons.calculate_outlined,
  ),
  ExerciseDef(
    key: 'reaction_tap',
    category: ExerciseCategory.reaction,
    label: 'لمس الهدف فور ظهوره',
    description: 'يظهر هدف عشوائي — لمسه بأسرع ما يمكن وقياس الزمن',
    icon: Icons.touch_app_outlined,
  ),
  ExerciseDef(
    key: 'reaction_discrimination',
    category: ExerciseCategory.reaction,
    label: 'تمييز اللون والشكل',
    description: 'اضغط على كل العناصر المطابقة للهدف المحدد',
    icon: Icons.category_outlined,
  ),
  ExerciseDef(
    key: 'reaction_tracking',
    category: ExerciseCategory.reaction,
    label: 'تتبع الهدف المتحرك',
    description: 'تتبع هدف بصري متحرك وفق مستوى الصعوبة',
    icon: Icons.track_changes_outlined,
  ),
  ExerciseDef(
    key: 'eye_near_far',
    category: ExerciseCategory.eye,
    label: 'التبديل بين القريب والبعيد',
    description: 'النظر إلى هدف قريب ثم بعيد مع مراعاة الراحة',
    icon: Icons.visibility_outlined,
  ),
  ExerciseDef(
    key: 'eye_tracking',
    category: ExerciseCategory.eye,
    label: 'تتبع الهدف ببطء',
    description: 'تتبع هدف متحرك ببطء وبشكل مريح',
    icon: Icons.pan_tool_outlined,
  ),
];

ExerciseDef? exerciseByKey(String key) {
  for (final def in exerciseDefs) {
    if (def.key == key) return def;
  }
  return null;
}

const int minLevel = 1;
const int maxLevel = 10;
const String appVersion = '1.0.0';

int clampLevel(int v) => v.clamp(minLevel, maxLevel);

/// رقم عشوائي بين [min] و[max] (متضمّن الطرفين).
int rnd(Random r, int min, int max) => min + r.nextInt(max - min + 1);
