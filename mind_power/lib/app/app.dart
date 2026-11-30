import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'theme_state.dart';
import 'screens/main_shell.dart';

class MindPowerApp extends StatefulWidget {
  const MindPowerApp({super.key});

  @override
  State<MindPowerApp> createState() => _MindPowerAppState();
}

class _MindPowerAppState extends State<MindPowerApp> {
  late final ThemeState _theme;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _theme = ThemeState();
    _load().then((_) {
      if (mounted) setState(() => _ready = true);
    });
  }

  Future<void> _load() async {
    await _theme.load();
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
                .copyWith(textScaleFactor: _theme.textScale),
            child: const MainShell(),
          ),
        ),
      ),
    );
  }
}
