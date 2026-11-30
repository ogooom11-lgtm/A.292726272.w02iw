import 'package:flutter/material.dart';

import 'theme_state.dart';

/// لوحة الألوان الأساسية للهوية الداكنة:
/// خلفيات سوداء وكحلية، بطاقات زرقاء، لمسات نيونية خفيفة.
class AppColors {
  static const Color background = Color(0xFF0A0E1A);
  static const Color surface = Color(0xFF101728);
  static const Color card = Color(0xFF162038);
  static const Color cardAlt = Color(0xFF1B2845);
  static const Color border = Color(0xFF243455);
  static const Color textPrimary = Color(0xFFEAF2FF);
  static const Color textSecondary = Color(0xFF8FA3C8);
  static const Color textMuted = Color(0xFF5A6B8C);
  static const Color success = Color(0xFF34D399);
  static const Color warning = Color(0xFFFBBF24);
  static const Color danger = Color(0xFFF87171);
}

ThemeData buildAppTheme(ThemeState state) {
  final accent = accentColorOf(state.accent);
  final cardColor = state.highContrast ? const Color(0xFF1A2740) : AppColors.card;
  final borderColor = state.highContrast ? const Color(0xFF3E5480) : AppColors.border;
  final textSecondary = state.highContrast ? const Color(0xFFC7D5F2) : AppColors.textSecondary;

  final scheme = ColorScheme.fromSeed(
    seedColor: accent,
    brightness: Brightness.dark,
  ).copyWith(
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
    outline: borderColor,
    outlineVariant: borderColor.withOpacity(0.5),
    error: AppColors.danger,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    cardColor: cardColor,
    dialogBackgroundColor: AppColors.surface,
    dividerColor: borderColor,
    splashFactory: InkSparkle.splashFactory,
    fillColor: AppColors.surface,
    textTheme: scheme.textTheme.copyWith(
      titleLarge: scheme.textTheme.titleLarge?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: scheme.textTheme.titleMedium?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: scheme.textTheme.bodyLarge?.copyWith(color: AppColors.textPrimary),
      bodyMedium: scheme.textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary),
      bodySmall: scheme.textTheme.bodySmall?.copyWith(color: textSecondary),
    ),
  );
}

/// أسلوب موحّد لبطاقات التطبيق (داكن أنيق بحدود زرقاء خفيفة).
BoxDecoration appCardDecoration(BuildContext context, {double radius = 16}) {
  final theme = Theme.of(context);
  final accent = accentColorOf(themeStateOf(context).accent);
  return BoxDecoration(
    color: theme.cardColor,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: theme.dividerColor, width: 1),
    boxShadow: [
      BoxShadow(
        color: accent.withOpacity(0.08),
        blurRadius: 24,
        offset: const Offset(0, 8),
      ),
    ],
  );
}

/// زر رئيسي بنيون.
Widget primaryButton(BuildContext context, {required VoidCallback onTap, required String label}) {
  final accent = accentColorOf(themeStateOf(context).accent);
  return ElevatedButton(
    onPressed: onTap,
    style: ElevatedButton.styleFrom(
      backgroundColor: accent,
      foregroundColor: const Color(0xFF06121F),
      minimumSize: const Size.fromHeight(52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
    ),
    child: Text(label),
  );
}
