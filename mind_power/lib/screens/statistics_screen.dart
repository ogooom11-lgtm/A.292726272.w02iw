import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../app/theme_state.dart';
import '../models/user_progress.dart';
import '../services/daily_goal.dart';
import '../services/insights.dart';
import '../services/local_storage.dart';
import '../utils/app_constants.dart';
import '../widgets/bar_chart.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/progress_card.dart';

/// صفحة الإحصائيات: تطور كل مهارة على حدة، الهدف والسلسلة، والتحليل الذكي.
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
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

  @override
  Widget build(BuildContext context) {
    final p = _progress;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('الإحصائيات'),
        centerTitle: true,
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SafeArea(
        child: p == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  DashboardCard(
                    icon: Icons.auto_awesome_outlined,
                    title: 'سلسلة التدريب',
                    value: '$_streak أيام',
                    subtitle: _streak > 0 ? 'استمرارية رائعة' : 'ابدأ السلسلة اليوم',
                    accent: _streak > 0,
                  ),
                  const SizedBox(height: 14),
                  DashboardCard(
                    icon: Icons.flag_outlined,
                    title: 'الهدف اليومي',
                    value: '$_doneMinutes / $_goalMinutes د',
                    subtitle: _doneMinutes >= _goalMinutes ? 'تحقق الهدف ✓' : 'باقي للهدف',
                  ),
                  const SizedBox(height: 18),
                  _weeklyChart(p),
                  const SizedBox(height: 22),
                  _insightsSection(p),
                  const SizedBox(height: 22),
                  Text(
                    'تطور كل مهارة على حدة',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  ..._skillCards(p),
                  const SizedBox(height: 24),
                ],
              ),
      ),
    );
  }

  Widget _insightsSection(UserProgress p) {
    final tips = Insights.of(p);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.lightbulb_outline, size: 18),
            const SizedBox(width: 6),
            const Text('تحليل ذكي لأدائك',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          ],
        ),
        const SizedBox(height: 10),
        for (final tip in tips)
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: AppColors.border, width: 1),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(tip.icon,
                      size: 22, color: accentColorOf(themeStateOf(context).accent)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tip.title,
                            style: const TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text(tip.text,
                            style: const TextStyle(
                                fontSize: 13, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  List<ProgressCard> _skillCards(UserProgress p) {
    return [
      for (final def in exerciseDefs)
        ProgressCard(
          def: def,
          level: p.progressOf(def.key)?.level ?? 1,
          accuracy: p.progressOf(def.key)?.accuracy ?? 0.0,
          rounds: p.progressOf(def.key)?.totalRounds ?? 0,
          bestTimeText: p.progressOf(def.key)?.bestTimeMs == 0
              ? '—'
              : 'الأفضل: ${_fmtTime(p.progressOf(def.key)!.bestTimeMs)}',
          bestAccuracy: p.progressOf(def.key)?.bestAccuracy ?? 0.0,
        ),
    ];
  }

  Widget _weeklyChart(UserProgress p) {
    final now = DateTime.now();
    final names = ['أحد', 'إثن', 'ثلا', 'أرب', 'خمي', 'جمع', 'سبت'];
    final data = <({String label, double value})>[];
    for (var i = 6; i >= 0; i--) {
      final d = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final key = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      final seconds = p.sessions
          .where((s) => s.dayKey == key)
          .map((s) => s.seconds)
          .fold(0, (a, b) => a + b);
      data.add((label: names[d.weekday % 7], value: seconds / 60.0));
    }
    return BarChart(data: data, title: 'آخر 7 أيام', valueLabel: 'دقيقة');
  }

  String _fmtTime(int seconds) {
    if (seconds <= 0) return '0 د';
    final m = (seconds / 60).floor();
    if (m < 60) return '$m د';
    return '${m / 60} س';
  }
}
