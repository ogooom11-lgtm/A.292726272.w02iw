import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_theme.dart';
import '../../app/theme_state.dart';
import '../../services/exercise_timer.dart';
import '../../services/local_storage.dart';
import '../../services/training_engine.dart';
import '../../utils/app_constants.dart';
import '../../widgets/exercise_shell.dart';

class ReactionTrackingScreen extends StatefulWidget {
  const ReactionTrackingScreen({super.key});

  @override
  State<ReactionTrackingScreen> createState() =>
      _ReactionTrackingScreenState();
}

class _ReactionTrackingScreenState
    extends State<ReactionTrackingScreen> with TickerProviderStateMixin
    with SingleTickerProviderStateMixin {
  static const String exerciseKey = 'reaction_tracking';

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

  Size _area = Size.zero;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _rounds = themeStateOf(context).sessionRounds;
  }

  Future<void> _load() async {
    final p = await LocalStorage.loadProgress();
    _level = p.progressOf(exerciseKey)?.level ?? 1;
    if (mounted) _begin();
  }

  void _begin() {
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
    _controller.duration = Duration(
      milliseconds: (3500 - _level * 150).clamp(1800, 3500),
    );
    _controller.forward(from: 0);
  }

  void _sweepDone() {
    _total++;
    setState(() => _round++);
    if (_round >= _rounds) {
      _finish();
    } else {
      _startSweep();
    }
  }

  Offset _dotPos(double t) {
    final w = _area.width;
    final h = _area.height;
    final x = 60 + t * (w - 120);
    final y = h / 2 + (h * 0.18) * math.sin(t * 2 * math.pi);
    return Offset(x, y);
  }

  void _tap(Offset pos) {
    final t = _controller.value;
    final dot = _dotPos(t);
    final zoneLeft = _area.width * 0.35;
    final zoneRight = _area.width * 0.65;
    final ok = dot.dx >= zoneLeft && dot.dx <= zoneRight &&
        (dot.dy - pos.dy).abs() < 70;
    setState(() {
      _total++;
      if (ok) {
        _correct++;
      } else {
        _errors++;
      }
    });
    if (themeStateOf(context).vibration) HapticFeedback.light();
    if (ok) {
      _controller.stop();
      setState(() => _round++);
      if (_round >= _rounds) {
        _finish();
      } else {
        _startSweep();
      }
    }
  }

  void _skipRound() {
    setState(() {
      _skipped++;
      _round++;
      _controller.stop();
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
        title: 'تتبع الهدف المتحرك',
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
    return ExerciseShell(
      title: 'تتبع الهدف المتحرك',
      level: _level,
      roundText: 'الجولة ${_round + 1} / $_rounds',
      timerText: _timer.text,
      onSkip: _skipRound,
      onStop: _finish,
      child: LayoutBuilder(builder: (context, constraints) {
        _area = constraints.biggest;
        return GestureDetector(
          onTapDown: (det) => _tap(det.localPosition),
          child: Container(
            color: AppColors.background,
            child: Stack(
              children: [
                Positioned(
                  left: _area.width * 0.35,
                  top: 0,
                  bottom: 0,
                  width: _area.width * 0.3,
                  child: Container(
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: accent.withValues(alpha: 0.25), width: 1),
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final pos = _dotPos(_controller.value);
                    return Positioned(
                      left: pos.dx - 26,
                      top: pos.dy - 26,
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                                color: accent.withValues(alpha: 0.6),
                                blurRadius: 24),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const Center(
                  child: Text(
                    'الطّبق التركيز عندما يمر الهدف في المنطقة المضيئة',
                    style: TextStyle(
                        color: Color(0xFF5A6B8C), fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
