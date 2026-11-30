import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../app/theme_state.dart';
import '../models/user_progress.dart';
import '../services/local_storage.dart';
import '../utils/app_constants.dart';
import '../widgets/dashboard_card.dart';
import 'training_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  UserProgress? _progress;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  Future<void> _load() async {
    final p = await LocalStorage.loadProgress();
    if (mounted) setState(() => _progress = p);
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'صباحاً';
    if (hour >= 12 && hour < 17) return 'بعد الظهر';
    if (hour >= 17 && hour < 20) return 'مساءً';
    return 'ليلاً';
  }

  @override
  Widget build(BuildContext context) {
    final theme = themeStateOf(context);
    final p = _progress;
    final todayKey = DateTime.now().toIso8601String().substring(0, 10);

    List<SessionRecord> todaySessions = [];
    if (p != null) {
      todaySessions = p.sessions.where((s) => s.dayKey == todayKey).toList();
    }
    final todaySeconds = todaySessions
        .map((s) => s.seconds)
        .fold(0, (a, b) => a + b);
    final avgAccuracy = p == null || p.exercises.isEmpty
        ? 0.0
        : p.exercises.values
            .map((e) => e.accuracy)
            .fold(0.0, (a, b) => a + b) /
            p.exercises.values.length;
    final overallLevel = p == null || p.exercises.isEmpty
        ? 1
        : p.exercises.values
            .map((e) => e.level)
            .reduce(int max);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'مرحباً — $_greeting()',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.cardAlt,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border, width: 1),
                  ),
                  child: Text(
                    DateTime.now().toStringAsFixed(0).substring(0, 12),
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            primaryButton(
              context,
              label: 'ابدأ تدريب اليوم',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const TrainingScreen()),
              ),
            ),
            const SizedBox(height: 20),
            DashboardCard(
              icon: Icons.bolt_outlined,
              title: 'وقت التدريب اليوم',
              value: _fmtTime(todaySeconds),
              subtitle: '${todaySessions.length} جلسة اليوم',
              accent: true,
            ),
            const SizedBox(height: 14),
            DashboardCard(
              icon: Icons.workspace_premium_outlined,
              title: 'المستوى العام',
              value: '$overallLevel',
              subtitle: 'من أصل $maxLevel — تقدُّم تكيُفي',
            ),
            const SizedBox(height: 14),
            DashboardCard(
              icon: Icons.psychology_outlined,
              title: 'متوسط الدقة',
              value: '${(avgAccuracy * 100).toStringAsFixed(0)}%',
              subtitle: 'عبر جميع المهارات',
            ),
            const SizedBox(height: 20),
            const _TipCard(),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('📚 الأقسام',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  const Text(
                    'تدريب العقل والذاكرة، الحساب الذهني، سرعة الاستجابة، والراحة البصرية. اختر قسماً من شريط التمرين للبدء، وكل نتيجة تُحسّن مستوى الصعوبة تلقائياً.',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  String _fmtTime(int seconds) {
    if (seconds <= 0) return '0 د';
    return '${(seconds / 60).floor()} د';
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard();

  @override
  Widget build(BuildContext context) {
    final accent = accentColorOf(themeStateOf(context).accent);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withOpacity(0.35), width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.eye_outlined, size: 24),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'نصيحة للراحة البصرية: كل 20 دقيقة انظر إلى مسافة بعيدة لمدة 20 ثانية، وخذ فواصل من الشاشة.',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }
}
