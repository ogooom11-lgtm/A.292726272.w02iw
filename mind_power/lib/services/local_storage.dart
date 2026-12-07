import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_progress.dart';

/// التخزين المحلي للبيانات والإعدادات على الهاتف فقط، دون خادم.
class LocalStorage {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;
  }

  static SharedPreferences get _p {
    final p = _prefs;
    if (p == null) {
      throw StateError('LocalStorage.init() لم يتم استدعاؤه بعد');
    }
    return p;
  }

  static Future<void> saveProgress(UserProgress progress) async {
    await _p.setString('progress', jsonEncode(progress.toJson()));
  }

  static Future<UserProgress> loadProgress() async {
    final raw = _p.getString('progress');
    if (raw == null) return UserProgress.create();
    return UserProgress.fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
  }

  static Future<void> saveSettings(Map<String, dynamic> settings) async {
    await _p.setString('settings', jsonEncode(settings));
  }

  /// يحفظ إعداداً واحداً دون مسح الإعدادات الأخرى.
  static Future<void> setSetting(String key, Object value) async {
    final s = (await loadSettings()) ?? {};
    s[key] = value;
    await saveSettings(s);
  }

  static Future<bool> getFlag(String key) async {
    final s = await loadSettings() ?? {};
    return s[key] as bool? ?? false;
  }

  static Future<Map<String, dynamic>?> loadSettings() async {
    final raw = _p.getString('settings');
    if (raw == null) return null;
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  static Future<void> saveEyeSettings(double speed, double size) async {
    await _p.setString('eye_settings', jsonEncode({'speed': speed, 'size': size}));
  }

  static Future<({double speed, double size})> loadEyeSettings() async {
    final raw = _p.getString('eye_settings');
    if (raw == null) return const (speed: 0.5, size: 0.7);
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return (
      speed: (map['speed'] as num).toDouble(),
      size: (map['size'] as num).toDouble(),
    );
  }

  /// نسخة احتياطية محلية كاملة (تقدم + إعدادات).
  static Future<String> exportBackup() async {
    final progress = await loadProgress();
    final settings = await loadSettings();
    return jsonEncode({
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'progress': progress.toJson(),
      'settings': settings ?? {},
    });
  }

  static Future<bool> importBackup(String json) async {
    try {
      final map = jsonDecode(json) as Map<String, dynamic>;
      final progressMap = map['progress'] as Map<String, dynamic>?;
      if (progressMap != null) {
        await saveProgress(UserProgress.fromJson(progressMap));
      }
      final settings = map['settings'] as Map<String, dynamic>?;
      if (settings != null) {
        await saveSettings(settings);
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> clearAll() async {
    await _p.clear();
  }
}
