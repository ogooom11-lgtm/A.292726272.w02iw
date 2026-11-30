import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../app/theme_state.dart';
import '../models/user_progress.dart';
import '../services/local_storage.dart';
import '../utils/app_constants.dart';
import '../widgets/bar_chart.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/progress_card.dart';

/// صفحة الإحصائيات: تطور كل مهارة على حدة + مخطط أسبوعي.
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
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
                    icon: Icons.event_note_outlined,
                    title: 'إجمالي الجلسات',
                    value: '${p.sessions.length}',
                    accent: true,
                  ),
                  const SizedBox(height: 14),
                  DashboardCard(
                    icon: Icons.calendar_today_outlined,
                    title: 'أيام التدريب',
                    value: '${p.trainingDays}',
                  ),
                  const SizedBox(height: 14),
                  DashboardCard(
                    icon: Icons.timer_outlined,
                    title: 'وقت التدريب الكلي',
                    value: _fmtTime(p.totalSeconds),
                  ),
                  const SizedBox(height: 18),
                  _weeklyChart(p),
                  const SizedBox(height: 22),
                  Text(
                    'تطور كل مهارة على حدة',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  for (final def in exerciseDefs)
                    ProgressCard(
                      def: def,
                      level: p.progressOf(def.key)?.level ?? 1,
                      accuracy: p.progressOf(def.key)?.accuracy ?? 0.0,
                      rounds: p.progressOf(def.key)?.totalRounds ?? 0,
                      bestTimeText: p.progressOf(def.key)?.bestTimeMs == 0
                          ? '—'
                          : 'الأفضل: ${_fmtTime(p.progressOf(def.key)!.bestTimeMs)}',
                    ),
                  const SizedBox(height: 24),
                ],
              ),
      ),
    );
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
