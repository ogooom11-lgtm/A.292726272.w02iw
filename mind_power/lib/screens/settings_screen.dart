import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/app_theme.dart';
import '../app/theme_state.dart';
import '../services/local_storage.dart';
import '../utils/app_constants.dart';

/// صفحة الإعدادات والتخصيص.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = themeStateOf(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('الإعدادات'),
        centerTitle: true,
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _SectionTitle('المظهر'),
            const SizedBox(height: 12),
            Text('لون التمييز',
                style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final a in AccentColor.values)
                  _AccentPicker(
                    color: accentColorOf(a),
                    selected: theme.accent == a,
                    onTap: () => theme.accent = a,
                  ),
              ],
            ),
            const SizedBox(height: 20),
            _SliderSetting(
              icon: Icons.format_size_outlined,
              title: 'حجم النص',
              value: theme.textScale,
              min: 0.8,
              max: 1.6,
              onChanged: (v) => theme.textScale = v,
            ),
            const SizedBox(height: 14),
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              value: theme.highContrast,
              onChanged: (v) => theme.highContrast = v,
              title: const Text('تباين أعلى',
                  style: TextStyle(color: AppColors.textPrimary)),
              subtitle: const Text('وضوح أعلى للألوان والحدود',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              activeColor: accentColorOf(theme.accent),
              side: BorderSide(color: AppColors.border),
            ),
            const SizedBox(height: 24),
            _SectionTitle('التدريب'),
            const SizedBox(height: 12),
            _SliderSetting(
              icon: Icons.repeat_one_outlined,
              title: 'عدد الجولات في الجلسة',
              value: theme.sessionRounds.toDouble(),
              min: 1,
              max: 10,
              display: theme.sessionRounds.toString(),
              onChanged: (v) => theme.sessionRounds = v.round(),
            ),
            const SizedBox(height: 14),
            Card(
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
                        Icon(Icons.flag_outlined,
                            size: 20, color: accentColorOf(theme.accent)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text('الهدف اليومي للتدريب',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                        ),
                        Text('${theme.dailyGoalMinutes} د',
                            style: TextStyle(
                                color: accentColorOf(theme.accent),
                                fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final g in const [10, 15, 20, 30])
                          GestureDetector(
                            onTap: () => theme.dailyGoalMinutes = g,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width: 70,
                              height: 44,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: theme.dailyGoalMinutes == g
                                    ? accentColorOf(theme.accent).withOpacity(0.16)
                                    : AppColors.cardAlt,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: theme.dailyGoalMinutes == g
                                        ? accentColorOf(theme.accent).withOpacity(0.6)
                                        : AppColors.border,
                                    width: 1),
                              ),
                              child: Text(
                                '$g د',
                                style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    color: theme.dailyGoalMinutes == g
                                        ? accentColorOf(theme.accent)
                                        : AppColors.textSecondary),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              value: theme.vibration,
              onChanged: (v) => theme.vibration = v,
              title: const Text('الاهتزاز',
                  style: TextStyle(color: AppColors.textPrimary)),
              subtitle: const Text('مؤثر حسي عند الإجابات',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              activeColor: accentColorOf(theme.accent),
              side: BorderSide(color: AppColors.border),
            ),
            const SizedBox(height: 24),
            _SectionTitle('البيانات والخصوصية'),
            const SizedBox(height: 12),
            _ActionTile(
              icon: Icons.copy_outlined,
              title: 'نسخ النسخة الاحتياطية',
              subtitle: 'كل النتائج والإعدادات (ملف نصي)',
              onTap: () async {
                final backup = await LocalStorage.exportBackup();
                await Clipboard.setData(ClipboardData(text: backup));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم نسخ النسخة الاحتياطية')),
                  );
                }
              },
            ),
            const SizedBox(height: 12),
            _ActionTile(
              icon: Icons.download_outlined,
              title: 'استعادة النسخة الاحتياطية',
              subtitle: 'الصق الملف المنسوخ واستعد بياناتك',
              onTap: () => _import(context, theme),
            ),
            const SizedBox(height: 12),
            _ActionTile(
              icon: Icons.delete_outline,
              title: 'حذف جميع البيانات',
              subtitle: 'إعادة التطبيق إلى حالته الأولية',
              danger: true,
              onTap: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('حذف جميع البيانات؟'),
                    content: const Text(
                      'سيتم حذف كل النتائج والإعدادات. هذا الإجراء لا يمكن التراجع عنه.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: const Text('تراجع'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: const Text('حذف'),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
                  await theme.resetAndReload();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم حذف جميع البيانات')),
                    );
                  }
                }
              },
            ),
            const SizedBox(height: 24),
            _SectionTitle('عن التطبيق'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.psychology_outlined,
                          color: accentColorOf(theme.accent)),
                      const SizedBox(width: 8),
                      Text('Mind Power — الإصدار $appVersion',
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'تطبيق شخصي لتدريب العقل والحساب والانتباه والمهارات البصرية، يعمل دون إنترنت ويحفظ بياناتك محلياً على الهاتف فقط. لا يشكّل بديلاً عن الفحص أو العلاج الطبي، ولا يقدّم ادعاءات طبية بشأن تمارين العين.',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Future<void> _import(BuildContext context, ThemeState theme) async {
    final pre = await Clipboard.getData();
    final controller = TextEditingController(text: pre?.text ?? '');
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('استعادة النسخة الاحتياطية'),
        content: SizedBox(
          width: double.maxFinite,
          child: TextField(
            controller: controller,
            maxLines: 6,
            style: const TextStyle(fontFamily: 'monospace'),
            decoration: const InputDecoration(
              hintText: 'الصق النص المنسوخ هنا…',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: const Text('استعادة'),
          ),
        ],
      ),
    );
    if (text == null || text.isEmpty) return;
    final ok = await LocalStorage.importBackup(text);
    if (!ok) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('الملف غير صالح، تأكد من النص')),
        );
      }
      return;
    }
    await theme.load();
    theme.notifyListeners();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم استعادة البيانات')),
      );
    }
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

class _AccentPicker extends StatelessWidget {
  const _AccentPicker({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? color : AppColors.border,
            width: selected ? 3 : 0,
          ),
        ),
        child: selected
            ? const Icon(Icons.check, color: Color(0xFF06121F), size: 22)
            : null,
      ),
    );
  }
}

class _SliderSetting extends StatelessWidget {
  const _SliderSetting({
    required this.icon,
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.display,
  });

  final IconData icon;
  final String title;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final String? display;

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
                Icon(icon, size: 20, color: accent),
                const SizedBox(width: 8),
                Expanded(child: Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w700))),
                Text(display ?? value.toStringAsFixed(2),
                    style: TextStyle(color: accent, fontWeight: FontWeight.w700)),
              ],
            ),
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
                  min: min,
                  max: max,
                  divisions: (max - min) > 5 ? 8 : null,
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

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final accent = accentColorOf(themeStateOf(context).accent);
    final color = danger ? AppColors.danger : accent;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.border, width: 1),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: color),
        title: Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary)),
        subtitle: Text(subtitle,
            style: const TextStyle(
                fontSize: 12, color: AppColors.textSecondary)),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
      ),
    );
  }
}
