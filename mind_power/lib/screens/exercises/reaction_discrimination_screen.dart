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
import '../../widgets/geo_tile.dart';

class ReactionDiscriminationScreen extends ConsumerStatefulWidget {
  const ReactionDiscriminationScreen({super.key});

  @override
  ConsumerState<ReactionDiscriminationScreen> createState() =>
      _ReactionDiscriminationScreenState();
}

class _ReactionDiscriminationScreenState
    extends ConsumerState<ReactionDiscriminationScreen> {
  static const String exerciseKey = 'reaction_discrimination';

  final _rng = Random();
  late final ExerciseTimer _timer;
  Timer? _roundTimer;

  int _level = 1;
  int _rounds = 5;
  int _sessionStart = 0;
  int _round = 0;
  int _total = 0;
  int _correct = 0;
  int _errors = 0;
  int _skipped = 0;
  int _left = 10;

  _Target _target = const _Target(color: Color(0xFF2FB6FF), shape: GeoShape.circle);
  List<({int row, int col, Color color, GeoShape shape, bool isTarget})> _cells = [];
  final Set<int> _doneIdx = {};
  final Set<int> _wrongIdx = {};
  int _gridSize = 4;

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
    _startRound();
  }

  void _startRound() {
    _gridSize = (4 + _level).clamp(4, 6);
    final k = (4 + _level).clamp(4, 8);
    final targetColor = kPalette[_rng.nextInt(kPalette.length)];
    final targetShape = GeoShape.values[_rng.nextInt(GeoShape.values.length)];
    setState(() {
      _target = _Target(color: targetColor, shape: targetShape);
      _cells = [];
      _doneIdx.clear();
      _wrongIdx.clear();
      final taken = <int>{};
      var placed = 0;
      while (placed < k) {
        final idx = _rng.nextInt(_gridSize * _gridSize);
        if (taken.contains(idx)) continue;
        taken.add(idx);
        _cells.add((
          row: idx ~/ _gridSize,
          col: idx % _gridSize,
          color: targetColor,
          shape: targetShape,
          isTarget: true,
        ));
        placed++;
      }
      while (_cells.length < _gridSize * _gridSize) {
        final idx = _rng.nextInt(_gridSize * _gridSize);
        if (taken.contains(idx)) continue;
        taken.add(idx);
        _cells.add((
          row: idx ~/ _gridSize,
          col: idx % _gridSize,
          color: kPalette[_rng.nextInt(kPalette.length)],
          shape: GeoShape.values[_rng.nextInt(GeoShape.values.length)],
          isTarget: false,
        ));
      }
      _total += k;
      _left = 12;
    });
    _roundTimer?.cancel();
    _roundTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _left--;
        if (_left <= 0) _roundEnd();
      });
    });
  }

  void _tapCell(int index) {
    if (_wrongIdx.contains(index)) return;
    final cell = _cells[index];
    if (!cell.isTarget) {
      setState(() {
        _errors++;
        _wrongIdx.add(index);
      });
      if (themeStateOf(context).vibration) HapticFeedback.light();
      return;
    }
    setState(() {
      _correct++;
      _doneIdx.add(index);
      _cells[index] = (
        row: cell.row,
        col: cell.col,
        color: cell.color,
        shape: cell.shape,
        isTarget: false,
      );
    });
    if (themeStateOf(context).vibration) HapticFeedback.mediumImpact();
  }

  void _skipRound() {
    _roundTimer?.cancel();
    setState(() {
      _skipped += 1;
      _round++;
    });
    _proceed();
  }

  void _roundEnd() {
    _roundTimer?.cancel();
    _roundTimer = null;
    setState(() => _round++);
    _proceed();
  }

  void _proceed() {
    if (_round >= _rounds) {
      _finish();
      return;
    }
    _startRound();
  }

  Future<void> _finish() async {
    _timer.stop();
    _roundTimer?.cancel();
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
        title: 'تمييز اللون والشكل',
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
    _roundTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExerciseShell(
      title: 'تمييز اللون والشكل',
      level: _level,
      roundText: _left > 0 ? 'الباقي $_left ث' : 'الجولة ${_round + 1} / $_rounds',
      timerText: _timer.text,
      onSkip: _skipRound,
      onStop: _finish,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('اضغط على كل العناصر المطابقة: ',
                      style: TextStyle(color: AppColors.textSecondary)),
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: GeoTile(
                      shape: _target.shape,
                      color: _target.color,
                      size: 28,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: _gridSize,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                    ),
                    itemCount: _cells.length,
                    itemBuilder: (context, index) {
                      final cell = _cells[index];
                      return GestureDetector(
                        onTap: () => _tapCell(index),
                        child: SizedBox(
                          child: GeoTile(
                            shape: cell.shape,
                            color: cell.color,
                            size: 60,
                            correct: _doneIdx.contains(index),
                            wrong: _wrongIdx.contains(index),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Target {
  const _Target({required this.color, required this.shape});
  final Color color;
  final GeoShape shape;
}
