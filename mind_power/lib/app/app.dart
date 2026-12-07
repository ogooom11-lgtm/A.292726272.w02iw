import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'theme_state.dart';
import '../screens/main_shell.dart';
import '../screens/onboarding_screen.dart';
import '../services/local_storage.dart';

class MindPowerApp extends StatefulWidget {
  const MindPowerApp({super.key});

  @override
  State<MindPowerApp> createState() => _MindPowerAppState();
}

class _MindPowerAppState extends State<MindPowerApp> {
  late final ThemeState _theme;
  bool _ready = false;
  bool _showOnboarding = true;

  @override
  void initState() {
    super.initState();
    _theme = ThemeState();
    _load();
  }

  Future<void> _load() async {
    await _theme.load();
    _showOnboarding = await LocalStorage.getFlag('onboarding_done');
    if (mounted) setState(() => _ready = true);
  }

  void _dismissOnboarding() {
    if (mounted) setState(() => _showOnboarding = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return ThemeInherited(
      state: _theme,
      child: AnimatedBuilder(
        animation: _theme,
        builder: (context, child) => MaterialApp(
          title: 'Mind Power',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(_theme),
          home: MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(_theme.textScale)),
            child: _showOnboarding
                ? OnboardingScreen(onDone: _dismissOnboarding)
                : const MainShell(),
          ),
        ),
      ),
    );
  }
}
