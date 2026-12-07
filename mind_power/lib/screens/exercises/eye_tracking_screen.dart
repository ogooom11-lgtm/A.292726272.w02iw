import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../../app/theme_state.dart';
import '../../services/exercise_timer.dart';
import '../../services/local_storage.dart';
import '../../services/training_engine.dart';
import '../../widgets/exercise_shell.dart';

class EyeTrackingScreen extends StatefulWidget {
  const EyeTrackingScreen({super.key});

  @override
  State<EyeTrackingScreen> createState() => _EyeTrackingScreenState();
}

class _EyeTrackingScreenState extends State<EyeTrackingScreen> with TickerProviderStateMixin
    with SingleTickerProviderStateMixin {
  static const String exerciseKey = 'eye_tracking';

  late final AnimationController _controller;
  late final ExerciseTimer _timer;

  int _level = 1;
  int _rounds = 3;
  int _sessionStart = 0;
  int _round = 0;
  int _total = 0;
  int _correct = 0;
  int _errors = 0;
  int _skipped = 0;

  double _speed = 0.5;
  double _size = 0.7;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );
    _controller.addListener(() {
      if (mounted) setState(() {});
    });
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (mounted) _sweepDone();
      }
    });
    _timer = ExerciseTimer(onTick: () {
      if (mounted) setState(() {});
    });
    _load();
  }

  Future<void> _load() async {
    final p = await LocalStorage.loadProgress();
    _level = p.progressOf(exerciseKey)?.level ?? 1;
    final eye = await LocalStorage.loadEyeSettings();
    if (mounted) {
      setState(() {
        _speed = eye.speed;
        _size = eye.size;
      });
      _begin();
    }
  }

  void _begin() {
    _controller.duration = Duration(
      milliseconds: (2000 + (1 - _speed) * 6000).round(),
    );
    setState(() {
      _sessionStart = DateTime.now().millisecondsSinceEpoch;
      _round = 0;
      _total = 0;
      _correct = 0;
      _errors = 0;
      _skipped = 0;
    });
    _timer.start();
    _startSweep();
  }

  void _startSweep() {
    _controller.forward(from: 0);
  }

  void _sweepDone() {
    _total++;
    setState(() {
      _correct++;
      _round++;
    });
    if (_round >= _rounds) {
      _finish();
    } else {
      _startSweep();
    }
  }

  void _skipRound() {
    _controller.stop();
    setState(() {
      _skipped++;
      _round++;
    });
    if (_round >= _rounds) {
      _finish();
    } else {
      _startSweep();
    }
  }

  Future<void> _finish() async {
    _timer.stop();
    _controller.stop();
    final timeMs = DateTime.now().millisecondsSinceEpoch - _sessionStart;
    final outcome = await TrainingEngine.recordResult(
      exerciseKey,
      _correct,
      _total,
      timeMs,
      _errors,
      skipped: _skipped,
    );
    if (!mounted) return;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => ExerciseSummaryDialog(
        result: outcome.result,
        levelBefore: outcome.levelBefore,
        levelAfter: outcome.levelAfter,
        title: 'تتبع الهدف ببطء',
        onRetry: () {
          Navigator.of(ctx).pop();
          _begin();
        },
        onClose: () => Navigator.of(ctx).pop(),
      ),
    );
    Navigator.of(context).maybePop();
  }

  @override
  void dispose() {
    _timer.stop();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = accentColorOf(themeStateOf(context).accent);
    final radius = 18 + _size * 20;
    return ExerciseShell(
      title: 'تتبع الهدف ببطء',
      level: _level,
      roundText: 'الدورة ${_round + 1} / $_rounds',
      timerText: _timer.text,
      onSkip: _skipRound,
      onStop: _finish,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('راقب النقطة المتحركة ببطء برأسك وعينيك',
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 14)),
            ),
          ),
          Expanded(
            child: LayoutBuilder(builder: (context, constraints) {
              final w = constraints.biggest.width;
              final pos = Offset(
                radius + _controller.value * (w - radius * 2),
                constraints.biggest.height / 2,
              );
              return Stack(
                children: [
                  Positioned(
                    left: pos.dx - radius,
                    top: pos.dy - radius,
                    child: Container(
                      width: radius * 2,
                      height: radius * 2,
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                              color: accent.withValues(alpha: 0.6), blurRadius: 26),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _controller.status == AnimationStatus.completed
                        ? _sweepDone
                        : null,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: const Color(0xFF06121F),
                        minimumSize: const Size.fromHeight(48)),
                    child: const Text('تمّت المتابعة'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
