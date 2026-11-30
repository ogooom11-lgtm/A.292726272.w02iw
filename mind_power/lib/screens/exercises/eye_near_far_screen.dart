import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../../app/theme_state.dart';
import '../../services/exercise_timer.dart';
import '../../services/local_storage.dart';
import '../../services/training_engine.dart';
import '../../widgets/exercise_shell.dart';

class EyeNearFarScreen extends ConsumerStatefulWidget {
  const EyeNearFarScreen({super.key});

  @override
  ConsumerState<EyeNearFarScreen> createState() => _EyeNearFarScreenState();
}

enum _Phase { near, far }

class _EyeNearFarScreenState extends ConsumerState<EyeNearFarScreen> {
  static const String exerciseKey = 'eye_near_far';
  static const int _cycles = 3;

  late final ExerciseTimer _timer;
  Timer? _phaseTimer;

  int _level = 1;
  int _rounds = _cycles;
  int _sessionStart = 0;
  int _round = 0;
  int _total = 0;
  int _correct = 0;
  int _errors = 0;
  int _skipped = 0;

  _Phase _phase = _Phase.near;
  bool _active = false;

  @override
  void initState() {
    super.initState();
    _timer = ExerciseTimer(onTick: () {
      if (mounted) setState(() {});
    });
    _load();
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
      _active = true;
      _phase = _Phase.near;
    });
    _timer.start();
    _startPhase();
  }

  void _startPhase() {
    _phaseTimer?.cancel();
    final dur = _phase == _Phase.near ? const Duration(seconds: 4)
        : const Duration(seconds: 4);
    _phaseTimer = Timer(dur, (_) {
      if (!mounted || !_active) return;
      _advance();
    });
  }

  void _advance() {
    if (_phase == _Phase.near) {
      setState(() => _phase = _Phase.far);
      _startPhase();
    } else {
      setState(() {
        _correct++;
        _round++;
        _phase = _Phase.near;
      });
      if (_round >= _rounds) {
        _finish();
      } else {
        _startPhase();
      }
    }
  }

  void _manualNext() {
    if (!_active) return;
    _phaseTimer?.cancel();
    _advance();
  }

  void _skipRound() {
    if (!_active) return;
    _phaseTimer?.cancel();
    setState(() {
      _skipped++;
      _round++;
      _active = false;
    });
    if (_round >= _rounds) {
      _finish();
    } else {
      setState(() {
        _active = true;
        _phase = _Phase.near;
      });
      _startPhase();
    }
  }

  Future<void> _finish() async {
    _timer.stop();
    _phaseTimer?.cancel();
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
        title: 'التبديل بين القريب والبعيد',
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
    _phaseTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = accentColorOf(themeStateOf(context).accent);
    return ExerciseShell(
      title: 'التبديل بين القريب والبعيد',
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
              child: Text(
                _phase == _Phase.near
                    ? 'ركّز على النقطة القريبة'
                    : 'انظر إلى نقطة بعيدة على مسافة',
                style: TextStyle(
                    color: accent, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          Expanded(
            child: _phase == _Phase.near
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                                color: accent.withOpacity(0.5), blurRadius: 40),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text('نقطة قريبة — ثبّت نظرك عليها',
                          style: TextStyle(color: AppColors.textSecondary)),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('انظر إلى مسافة بعيدة (نصيحة 20-20-20)',
                          style: TextStyle(color: AppColors.textSecondary)),
                      const SizedBox(height: 24),
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: accent.withOpacity(0.7),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _active ? _manualNext : null,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: const Color(0xFF06121F),
                        minimumSize: const Size.fromHeight(48)),
                    child: const Text('التالي'),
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
