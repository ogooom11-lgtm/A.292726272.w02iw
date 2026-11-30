import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_theme.dart';
import '../../app/theme_state.dart';
import '../../services/exercise_timer.dart';
import '../../services/local_storage.dart';
import '../../services/training_engine.dart';
import '../../utils/app_constants.dart';
import '../../widgets/exercise_shell.dart';

class ReactionTapScreen extends ConsumerStatefulWidget {
  const ReactionTapScreen({super.key});

  @override
  ConsumerState<ReactionTapScreen> createState() => _ReactionTapScreenState();
}

class _ReactionTapScreenState extends ConsumerState<ReactionTapScreen> {
  static const String exerciseKey = 'reaction_tap';

  final _rng = Random();
  late final ExerciseTimer _timer;

  int _level = 1;
  int _rounds = 5;
  int _sessionStart = 0;
  int _round = 0;
  int _total = 0;
  int _correct = 0;
  int _errors = 0;
  int _skipped = 0;
  int _sessionMs = 0;
  int _avgText = 0;

  bool _waiting = false;
  bool _active = false;
  int _activeStart = 0;
  Offset _target = const Offset(0, 0);
  Size _area = Size.zero;

  @override
  void initState() {
    super.initState();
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
    // انتظار رسمة الشاشة أولاً حتى نعرف حجم المنطقة قبل ظهور الهدف.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _begin();
    });
  }

  int get _timeoutMs => (2800 - _level * 150).clamp(1200, 2800);

  void _begin() {
    setState(() {
      _sessionStart = DateTime.now().millisecondsSinceEpoch;
      _sessionMs = 0;
      _round = 0;
      _total = 0;
      _correct = 0;
      _errors = 0;
      _skipped = 0;
    });
    _timer.start();
    _startRound();
  }

  Future<void> _startRound() async {
    setState(() {
      _waiting = true;
      _active = false;
    });
    await Future.delayed(Duration(
        milliseconds: rnd(_rng, 700, 1500)));
    if (!mounted) return;
    setState(() {
      _waiting = false;
      _active = true;
      _activeStart = DateTime.now().millisecondsSinceEpoch;
      _target = Offset(
        rnd(_rng, 40, max(80, _area.width - 140)),
        rnd(_rng, 40, max(80, _area.height - 140)),
      );
    });
    final t0 = DateTime.now().millisecondsSinceEpoch;
    await Future.delayed(Duration(milliseconds: _timeoutMs + 150));
    if (!mounted) return;
    if (_active) {
      final lateMs = DateTime.now().millisecondsSinceEpoch - t0;
      setState(() {
        _active = false;
        _total++;
        _errors++;
      });
      if (themeStateOf(context).vibration) HapticFeedback.light();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('انتهى الوقت — أبطأ قليلاً')));
      _proceed();
    }
  }

  void _tapTarget() {
    if (!_active) return;
    final ms = DateTime.now().millisecondsSinceEpoch - _activeStart;
    setState(() {
      _active = false;
      _total++;
    });
    if (ms <= _timeoutMs) {
      setState(() {
        _correct++;
        _sessionMs += ms;
      });
      if (themeStateOf(context).vibration) HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('${ms} مللي ثانية')));
    } else {
      setState(() => _errors++);
      if (themeStateOf(context).vibration) HapticFeedback.light();
    }
    _round++;
    _avgText = _sessionMs == 0 || _correct == 0
        ? 0
        : (_sessionMs / _correct).round();
    _proceed();
  }

  void _proceed() {
    if (_round >= _rounds) {
      _finish();
      return;
    }
    _startRound();
  }

  void _skipRound() {
    if (!_active && !_waiting) return;
    setState(() {
      _skipped++;
      _round++;
      _active = false;
      _waiting = false;
    });
    _proceed();
  }

  Future<void> _finish() async {
    _timer.stop();
    final timeMs = DateTime.now().millisecondsSinceEpoch - _sessionStart;
    final outcome = await TrainingEngine.recordResult(
      exerciseKey,
      _correct,
      _total,
      timeMs > 0 ? timeMs : _sessionMs,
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
        title: 'لمس الهدف فور ظهوره',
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = accentColorOf(themeStateOf(context).accent);
    return ExerciseShell(
      title: 'لمس الهدف فور ظهوره',
      level: _level,
      roundText: 'الجولة ${_round + 1} / $_rounds',
      timerText: _avgText > 0 ? 'متوسط $_avgText ملي' : _timer.text,
      onSkip: _skipRound,
      onStop: _finish,
      child: LayoutBuilder(builder: (context, constraints) {
        _area = constraints.biggest;
        return GestureDetector(
          onTap: _tapTarget,
          behavior: HitTestBehavior.opaque,
          child: Container(
            color: AppColors.background,
            child: Stack(
              children: [
                if (_waiting)
                  const Center(
                    child: Text('انتظار ظهور الهدف…',
                        style: TextStyle(color: AppColors.textSecondary)),
                  ),
                if (_active)
                  Positioned(
                    left: _target.dx,
                    top: _target.dy,
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: accent.withOpacity(0.6),
                            blurRadius: 28,
                          ),
                        ],
                      ),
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
