import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../app/theme_state.dart';

/// بطاقة مؤشرات لوحة المتابعة.
class DashboardCard extends StatelessWidget {
  const DashboardCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    this.subtitle,
    this.accent = false,
  });

  final IconData icon;
  final String title;
  final String value;
  final String? subtitle;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = accentColorOf(themeStateOf(context).accent);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: theme.dividerColor, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: accent ? accentColor.withValues(alpha: 0.14) : null,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: accent ? accentColor.withValues(alpha: 0.5) : theme.dividerColor),
              ),
              child: Icon(icon,
                  color: accent ? accentColor : theme.colorScheme.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: theme.textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(value,
                      style: theme.textTheme.titleLarge?.copyWith(
                          color: accent
                              ? accentColor
                              : AppColors.textPrimary,
                          fontSize: 22)),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(subtitle!,
                          style: theme.textTheme.bodySmall),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
