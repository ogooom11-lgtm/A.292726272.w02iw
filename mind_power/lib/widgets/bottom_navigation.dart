import 'package:flutter/material.dart';

import '../app/theme_state.dart';

/// الشريط السفلي الرئيسي: الرئيسية، التدريب، العين، الإحصائيات، الإعدادات.
class MainBottomNav extends StatelessWidget {
  const MainBottomNav({
    super.key,
    required this.index,
    required this.onChanged,
  });

  final int index;
  final ValueChanged<int> onChanged;

  static const _items = <(IconData, IconData, String)>[
    (Icons.home_outlined, Icons.home_rounded, 'الرئيسية'),
    (Icons.fitness_center_outlined, Icons.fitness_center, 'التدريب'),
    (Icons.visibility_outlined, Icons.visibility, 'العين'),
    (Icons.insights_outlined, Icons.insights, 'الإحصائيات'),
    (Icons.settings_outlined, Icons.settings, 'الإعدادات'),
  ];

  @override
  Widget build(BuildContext context) {
    final accent = accentColorOf(themeStateOf(context).accent);
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0D1422),
        border: Border(top: BorderSide(color: const Color(0xFF1F2A44), width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (var i = 0; i < _items.length; i++)
                _navItem(_items[i], i == index, accent, () => onChanged(i)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem((IconData icon, IconData iconSel, String label), bool selected,
      Color accent, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? accent.withValues(alpha: 0.12) : null,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? iconSel : icon,
                color: selected ? accent : const Color(0xFF5A6B8C),
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  color: selected ? accent : const Color(0xFF5A6B8C),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
