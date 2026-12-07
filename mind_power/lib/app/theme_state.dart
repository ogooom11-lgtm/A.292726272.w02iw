import 'package:flutter/material.dart';

import '../services/local_storage.dart';

/// ألوان التمييز النيونية المتاحة للتخصيص.
enum AccentColor { blue, cyan, purple, green }

Color accentColorOf(AccentColor a) {
  switch (a) {
    case AccentColor.blue:
      return const Color(0xFF2FB6FF);
    case AccentColor.cyan:
      return const Color(0xFF22D3EE);
    case AccentColor.purple:
      return const Color(0xFFA78BFA);
    case AccentColor.green:
      return const Color(0xFF34D399);
  }
}

/// حالة الثيم القابلة للتخصيص من شاشة الإعدادات.
class ThemeState extends ChangeNotifier {
  AccentColor _accent = AccentColor.blue;
  double _textScale = 1.0;
  bool _highContrast = false;
  int _sessionRounds = 5;
  bool _vibration = true;
  int _dailyGoalMinutes = 15;

  ThemeState();

  AccentColor get accent => _accent;
  double get textScale => _textScale;
  bool get highContrast => _highContrast;
  int get sessionRounds => _sessionRounds;
  bool get vibration => _vibration;
  int get dailyGoalMinutes => _dailyGoalMinutes;

  set accent(AccentColor v) {
    _accent = v;
    notifyListeners();
    persist();
  }

  set textScale(double v) {
    _textScale = v.clamp(0.8, 1.6);
    notifyListeners();
    persist();
  }

  set highContrast(bool v) {
    _highContrast = v;
    notifyListeners();
    persist();
  }

  set sessionRounds(int v) {
    _sessionRounds = v.clamp(1, 10);
    notifyListeners();
    persist();
  }

  set vibration(bool v) {
    _vibration = v;
    notifyListeners();
    persist();
  }

  set dailyGoalMinutes(int v) {
    _dailyGoalMinutes = v.clamp(5, 120);
    notifyListeners();
    persist();
  }

  /// يُستخدم بعد استعادة نسخة احتياطية لإعادة تطبيق الإعدادات.
  void refresh() => notifyListeners();

  Map<String, dynamic> toMap() => {
        'accent': _accent.name,
        'textScale': _textScale,
        'highContrast': _highContrast,
        'sessionRounds': _sessionRounds,
        'vibration': _vibration,
        'dailyGoalMinutes': _dailyGoalMinutes,
      };

  Future<void> persist() async {
    await LocalStorage.saveSettings(toMap());
  }

  Future<void> load() async {
    final s = await LocalStorage.loadSettings();
    if (s == null) {
      await persist();
      return;
    }
    final name = s['accent'];
    if (name is String) {
      _accent = AccentColor.values.firstWhere(
        (e) => e.name == name,
        orElse: () => _accent,
      );
    }
    _textScale = (s['textScale'] as num?)?.toDouble() ?? 1.0;
    _highContrast = s['highContrast'] as bool? ?? false;
    _sessionRounds = (s['sessionRounds'] as num?)?.toInt() ?? 5;
    _vibration = s['vibration'] as bool? ?? true;
    _dailyGoalMinutes = (s['dailyGoalMinutes'] as num?)?.toInt() ?? 15;
  }

  Future<void> resetAndReload() async {
    _accent = AccentColor.blue;
    _textScale = 1.0;
    _highContrast = false;
    _sessionRounds = 5;
    _vibration = true;
    _dailyGoalMinutes = 15;
    notifyListeners();
    await LocalStorage.clearAll();
    await persist();
  }
}

class _ThemeHolder extends InheritedNotifier<ThemeState> {
  const _ThemeHolder({required super.notifier, required super.child});

  static ThemeState of(BuildContext context) {
    final holder =
        context.dependOnInheritedWidgetOfExactType<_ThemeHolder>();
    if (holder == null) {
      throw StateError('ThemeState not found in widget tree');
    }
    return holder.notifier!;
  }
}

ThemeState themeStateOf(BuildContext context) => _ThemeHolder.of(context);

class ThemeInherited extends StatelessWidget {
  const ThemeInherited({super.key, required this.state, required this.child});

  final ThemeState state;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      _ThemeHolder(notifier: state, child: child);
}
