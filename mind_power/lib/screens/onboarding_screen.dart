import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../app/theme_state.dart';
import '../services/local_storage.dart';
import '../utils/app_constants.dart';

/// شاشة أول تشغيل: شرح الأقسام، الخصوصية، الحدود الصحية، وتحديد الهدف اليومي.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _sections = <({IconData icon, String title, String text})>[
    (
      icon: Icons.psychology_outlined,
      title: 'الذكاء والذاكرة',
      text: 'تدريبات الذاكرة والتركيز والمنطق وسرعة المعالجة، مع مستوى صعوبة يتكيف مع أدائك.',
    ),
    (
      icon: Icons.calculate_outlined,
      title: 'الحساب الذهني',
      text: 'جمع وطرح وضرب وقسمة ونسب وكسور وتحديات زمنية، مع التركيز على الدقة قبل السرعة.',
    ),
    (
      icon: Icons.flash_on_outlined,
      title: 'سرعة الاستجابة',
      text: 'لمس الأهداف والتمييز والتتبع، مع قياس زمن الاستجابة والأخطاء بدقة.',
    ),
    (
      icon: Icons.visibility_outlined,
      title: 'الراحة البصرية',
      text: 'تمارين آمنة ومريحة للعين مع تذكيرات بالفواصل، دون إجهاد أو ادعاءات طبية.',
    ),
  ];

  static const _goalOptions = <int>[10, 15, 20, 30];

  @override
  Widget build(BuildContext context) {
    final theme = themeStateOf(context);
    final accent = accentColorOf(theme.accent);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(28),
          children: [
            const SizedBox(height: 24),
            Center(
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(color: accent.withValues(alpha: 0.5), width: 2),
                ),
                child: Icon(Icons.psychology_outlined,
                    size: 48, color: accent),
              ),
            ),
            const SizedBox(height: 18),
            const Text('Mind Power',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text(
              'تطبيق شخصي لتدريب العقل والحساب والانتباه والمهارات البصرية',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 32),
            for (final s in _sections)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(color: AppColors.border, width: 1),
                  ),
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
                          child: Icon(s.icon, color: accent, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800)),
                              const SizedBox(height: 4),
                              Text(s.text,
                                  style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: accent.withValues(alpha: 0.3), width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.info_outline, size: 18),
                      SizedBox(width: 6),
                      Text('خصوصية وأمان',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'كل النتائج والإعدادات مخزّنة على هاتفك فقط، دون حساب أو إنترنت. التطبيق ليس بديلاً عن الفحص أو العلاج الطبي، وتمارين العين تراعي الراحة ولا تناسب جميع الحالات.',
                    style: TextStyle(
                        fontSize: 13, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            Row(
              children: [
                Expanded(
                  child: Text('الهدف اليومي للتدريب',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final g in _goalOptions)
                  GestureDetector(
                    onTap: () => theme.dailyGoalMinutes = g,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 76,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: theme.dailyGoalMinutes == g
                            ? accent.withValues(alpha: 0.16)
                            : AppColors.cardAlt,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: theme.dailyGoalMinutes == g
                                ? accent.withValues(alpha: 0.6)
                                : AppColors.border,
                            width: 1),
                      ),
                      child: Text(
                        '$g د',
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: theme.dailyGoalMinutes == g
                                ? accent
                                : AppColors.textSecondary),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: () async {
                await LocalStorage.setSetting('onboarding_done', true);
                if (mounted) widget.onDone();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: const Color(0xFF06121F),
                minimumSize: const Size.fromHeight(56),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                textStyle:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
              ),
              child: const Text('ابدأ التدريب'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
