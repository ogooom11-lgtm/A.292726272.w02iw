import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../app/theme_state.dart';
import '../models/user_progress.dart';
import '../services/daily_goal.dart';
import '../services/local_storage.dart';
import '../utils/app_constants.dart';
import '../utils/exercise_router.dart';
import '../widgets/dashboard_card.dart';
import 'training_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  UserProgress? _progress;
  int _streak = 0;
  int _doneMinutes = 0;
  int _goalMinutes = 15;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  Future<void> _load() async {
    final p = await LocalStorage.loadProgress();
    final goal = await DailyGoal.status();
    if (mounted) {
      setState(() {
        _progress = p;
        _streak = DailyGoal.streak(p);
        _doneMinutes = goal.doneMinutes;
        _goalMinutes = goal.goalMinutes;
      });
    }
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'صباحاً';
    if (hour >= 12 && hour < 17) return 'بعد الظهر';
    if (hour >= 17 && hour < 20) return 'مساءً';
    return 'ليلاً';
  }

  void _quickTrain() {
    final key = exerciseDefs[DateTime.now().microsecond % exerciseDefs.length].key;
    final screen = exerciseScreenFor(key);
    if (screen == null) return;
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final p = _progress;
    final todayKey = DailyGoal.todayKey();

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
            .reduce((a, b) => a > b ? a : b);
    final goalProgress = _goalMinutes <= 0 ? 0.0 : (_doneMinutes / _goalMinutes).clamp(0.0, 1.0).toDouble();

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
                    _dateText(),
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
                MaterialPageRoute<void>(builder: (_) => const TrainingScreen()),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _quickTrain,
                style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.border, width: 1),
                    minimumSize: const Size.fromHeight(44),
                    padding: const EdgeInsets.symmetric(vertical: 10)),
                child: const Text('⚡ تدريب سريع عشوائي'),
              ),
            ),
            const SizedBox(height: 20),
            _GoalCard(
              done: _doneMinutes,
              goal: _goalMinutes,
              progress: goalProgress,
              reached: goalProgress >= 1,
            ),
            const SizedBox(height: 14),
            DashboardCard(
              icon: Icons.auto_awesome_outlined,
              title: 'سلسلة التدريب',
              value: '$_streak أيام',
              subtitle: _streak > 0 ? 'استمر لزيادة السلسلة' : 'ابدأ اليوم لبناء سلسلتك',
              accent: _streak > 0,
            ),
            const SizedBox(height: 14),
            DashboardCard(
              icon: Icons.bolt_outlined,
              title: 'وقت التدريب اليوم',
              value: _fmtTime(todaySeconds),
              subtitle: '${todaySessions.length} جلسة اليوم',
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
                    'تدريب العقل والذاكرة، الحساب الذهني، سرعة الاستجابة، والراحة البصرية. اختر قسماً من شريط التدريب للبدء، وكل نتيجة تُحسّن مستوى الصعوبة تلقائياً.',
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

  String _dateText() {
    final d = DateTime.now();
    const months = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.done,
    required this.goal,
    required this.progress,
    required this.reached,
  });

  final int done;
  final int goal;
  final double progress;
  final bool reached;

  @override
  Widget build(BuildContext context) {
    final accent = accentColorOf(themeStateOf(context).accent);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: accent.withValues(alpha: 0.4), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.emoji_events_outlined, color: accent, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(reached ? '🎉 هدف اليوم مكتمل!' : 'هدف اليوم',
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
                Text(
                  '$done / $goal د',
                  style: TextStyle(color: accent, fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation(accent),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              reached
                  ? 'ممتاز! يمكنك إضافة جلسة أخرى أو أخذ قسط من الراحة البصرية.'
                  : 'أكمل ${_remaining()} دقيقة إضافية للوصول إلى الهدف',
              style: const TextStyle(
                  fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  int _remaining() => (goal - done).clamp(0, goal);
}

class _TipCard extends StatelessWidget {
  const _TipCard();

  @override
  Widget build(BuildContext context) {
    final accent = accentColorOf(themeStateOf(context).accent);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.35), width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.visibility_outlined, size: 24),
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
