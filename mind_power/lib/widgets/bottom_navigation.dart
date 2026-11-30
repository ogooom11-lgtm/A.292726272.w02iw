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
    final theme = themeStateOf(context);
    final accent = accentColorOf(theme.accent);
    return Container(
      decoration: BoxDecoration(
        color: AppColorsBg.nav,
        border: Border(top: BorderSide(color: AppColorsBg.divider, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (var i = 0; i < _items.length; i++) {
                final (icon, iconSel, label) = _items[i];
                final selected = i == index;
                GestureDetector(
                  onTap: () => onChanged(i),
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: selected ? accent.withOpacity(0.12) : null,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            selected ? iconSel : icon,
                            color: selected ? accent : AppColorsBg.muted,
                            size: 24,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w400,
                              color:
                                  selected ? accent : AppColorsBg.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ],
          ),
        ),
      ),
    );
  }
}

class AppColorsBg {
  static const Color nav = Color(0xFF0D1422);
  static const Color divider = Color(0xFF1F2A44);
  static const Color muted = Color(0xFF5A6B8C);
}
