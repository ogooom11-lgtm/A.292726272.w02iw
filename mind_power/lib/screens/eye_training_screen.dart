import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../app/theme_state.dart';
import '../utils/app_constants.dart';
import '../utils/exercise_router.dart';
import '../services/local_storage.dart';

/// صفحة العين: تمارين الراحة البصرية وإعدادات الحركة والحجم.
class EyeTrainingScreen extends StatefulWidget {
  const EyeTrainingScreen({super.key});

  @override
  State<EyeTrainingScreen> createState() => _EyeTrainingScreenState();
}

class _EyeTrainingScreenState extends State<EyeTrainingScreen> {
  double _speed = 0.5;
  double _size = 0.7;
  bool _reminder = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final eye = await LocalStorage.loadEyeSettings();
    final settings = await LocalStorage.loadSettings();
    if (mounted) {
      setState(() {
        _speed = eye.speed;
        _size = eye.size;
        _reminder = settings['break_reminder'] as bool? ?? true;
      });
    }
  }

  Future<void> _saveEye() async {
    await LocalStorage.saveEyeSettings(_speed, _size);
    await LocalStorage.saveSettings({'break_reminder': _reminder});
  }

  @override
  Widget build(BuildContext context) {
    final accent = accentColorOf(themeStateOf(context).accent);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('الراحة البصرية'),
        centerTitle: true,
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: accent.withOpacity(0.08),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: accent.withOpacity(0.35), width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.info_outline, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text('تمارين آمنة ومريحة',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'هذه التمارين للراحة والانتباه البصري فقط. لا تجهد العين ولا تتابع حركة سريعة لفترات طويلة. عند وجود ألم أو ازدواجية أو صداع أو تشوش مستمر، أوقف التدريب وراجع اختصاصي عيون.',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _EyeCard(
              def: exerciseByKey('eye_near_far')!,
              onTap: () => _open('eye_near_far'),
            ),
            const SizedBox(height: 14),
            _EyeCard(
              def: exerciseByKey('eye_tracking')!,
              onTap: () => _open('eye_tracking'),
            ),
            const SizedBox(height: 22),
            _SectionTitle('إعدادات الراحة'),
            const SizedBox(height: 8),
            _EyeSetting(
              title: 'سرعة حركة الأهداف',
              subtitle: 'أبطأ = أكثر راحة',
              value: _speed,
              onChanged: (v) {
                _speed = v;
                _saveEye();
              },
            ),
            const SizedBox(height: 14),
            _EyeSetting(
              title: 'حجم الأهداف',
              subtitle: 'أكبر = أقل إجهاداً للعين',
              value: _size,
              onChanged: (v) {
                _size = v;
                _saveEye();
              },
            ),
            const SizedBox(height: 14),
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              value: _reminder,
              onChanged: (v) {
                _reminder = v;
                _saveEye();
              },
              title: const Text('تذكير بفواصل 20-20-20',
                  style: TextStyle(color: AppColors.textPrimary)),
              subtitle: const Text(
                'تذكير بأخذ استراحة كل 20 دقيقة',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              activeColor: accent,
              side: BorderSide(color: AppColors.border),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _open(String key) {
    final screen = exerciseScreenFor(key);
    if (screen == null) return;
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      );
}

class _EyeCard extends StatelessWidget {
  const _EyeCard({required this.def, required this.onTap});
  final ExerciseDef def;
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
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(def.icon, color: accent, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(def.label, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(def.description,
                        style: TextStyle(
                            fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const Icon(Icons.play_arrow_rounded, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _EyeSetting extends StatelessWidget {
  const _EyeSetting({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final accent = accentColorOf(themeStateOf(context).accent);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.border, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
                Text(
                  '${(value * 100).round()}%',
                  style: TextStyle(color: accent, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(subtitle,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: accent,
                  inactiveTrackColor: AppColors.cardAlt,
                  thumbColor: accent,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                ),
                child: Slider(
                  value: value,
                  min: 0.2,
                  max: 1.0,
                  divisions: 8,
                  onChanged: onChanged,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
