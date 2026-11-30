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

enum _PatternKind { colorCycle, shapeCycle, numberStep }

class PatternsScreen extends ConsumerStatefulWidget {
  const PatternsScreen({super.key});

  @override
  ConsumerState<PatternsScreen> createState() => _PatternsScreenState();
}

class _PatternsScreenState extends ConsumerState<PatternsScreen> {
  static const String exerciseKey = 'patterns';

  final _rng = Random();
  late final ExerciseTimer _timer;

  int _level = 1;
  int _rounds = 5;
  int _sessionStart = 0;
  int _round = 0;
  int _questionInRound = 0;
  int _total = 0;
  int _correct = 0;
  int _errors = 0;
  int _skipped = 0;

  List<_Tile> _sequence = [];
  int _gapIndex = 0;
  _Tile _answer = const _Tile();
  List<_Tile> _options = [];
  OptionState _optionState = OptionState.idle;
  int _selected = -1;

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
      _questionInRound = 0;
      _total = 0;
      _correct = 0;
      _errors = 0;
      _skipped = 0;
    });
    _timer.start();
    _startRound();
  }

  void _startRound() {
    setState(() {
      _questionInRound = 0;
    });
    _nextQuestion();
  }

  void _nextQuestion() {
    _Tile answer;
    List<_Tile> sequence;
    int gapIndex;

    switch (_rng.nextInt(3)) {
      case 0:
        final c1 = kPalette[_rng.nextInt(kPalette.length)];
        final c2 = kPalette[_rng.nextInt(kPalette.length)];
        final len = (4 + _level).clamp(4, 7);
        sequence = List.generate(
          len,
          (i) => _Tile(kind: _TileKind.color, color: i.isEven ? c1 : c2),
        );
        gapIndex = rnd(_rng, 1, len - 2);
        answer = _Tile(kind: _TileKind.color, color: gapIndex.isEven ? c1 : c2);
      case 1:
        final shapes = <GeoShape>[
          GeoShape.circle,
          GeoShape.square,
          GeoShape.triangle,
        ];
        final len = (4 + _level).clamp(4, 7);
        final cycle = [
          shapes[_rng.nextInt(shapes.length)],
          shapes[_rng.nextInt(shapes.length)],
          shapes[_rng.nextInt(shapes.length)],
        ];
        sequence = List.generate(
          len,
          (i) => _Tile(kind: _TileKind.shape, shape: cycle[i % 3]),
        );
        gapIndex = rnd(_rng, 1, len - 2);
        answer = _Tile(kind: _TileKind.shape, shape: cycle[gapIndex % 3]);
      default:
        final step = rnd(_rng, 2, 3 + _level);
        final start = rnd(_rng, 2, 9);
        final len = (4 + _level).clamp(4, 7);
        sequence = List.generate(
          len,
          (i) => _Tile(kind: _TileKind.number, label: (start + i * step).toString()),
        );
        gapIndex = rnd(_rng, 1, len - 2);
        answer = _Tile(
            kind: _TileKind.number,
            label: (start + gapIndex * step).toString());
    }

    final options = <_Tile>[answer];
    while (options.length < 4) {
      final d = _distractor(answer);
      if (options.any((o) => _same(o, d))) continue;
      options.add(d);
    }
    options.shuffle(_rng);

    setState(() {
      _sequence = sequence;
      _gapIndex = gapIndex;
      _answer = answer;
      _options = options;
      _optionState = OptionState.idle;
      _selected = -1;
    });
  }

  _Tile _distractor(_Tile answer) {
    switch (answer.kind) {
      case _TileKind.number:
        return _Tile(
            kind: _TileKind.number,
            label: (rnd(_rng, 1, 30 + _level * 5)).toString());
      case _TileKind.color:
        return _Tile(
            kind: _TileKind.color,
            color: kPalette[_rng.nextInt(kPalette.length)]);
      case _TileKind.shape:
        return _Tile(
            kind: _TileKind.shape,
            shape: GeoShape.values[_rng.nextInt(GeoShape.values.length)]);
    }
  }

  bool _same(_Tile a, _Tile b) {
    if (a.kind != b.kind) return false;
    if (a.kind == _TileKind.number) return a.label == b.label;
    if (a.kind == _TileKind.color) return a.color == b.color;
    return a.shape == b.shape;
  }

  void _answer(int index) {
    if (_optionState != OptionState.idle) return;
    final ok = _same(_options[index], _answer);
    setState(() {
      _selected = index;
      _optionState = ok ? OptionState.correct : OptionState.wrong;
      _total++;
      if (ok) {
        _correct++;
      } else {
        _errors++;
      }
    });
    if (themeStateOf(context).vibration) HapticFeedback.light();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      _questionInRound++;
      if (_questionInRound >= 2) {
        setState(() => _round++);
        _proceed();
      } else {
        _nextQuestion();
      }
    });
  }

  void _skipRound() {
    if (_optionState != OptionState.idle) return;
    setState(() {
      _skipped++;
      _total++;
      _round++;
    });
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
        title: 'تدريب التعرف على الأنماط',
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
    return ExerciseShell(
      title: 'التعرف على الأنماط',
      level: _level,
      roundText: 'الجولة ${_round + 1} / $_rounds',
      timerText: _timer.text,
      onSkip: _skipRound,
      onStop: _finish,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('ما الشكل الذي يكمل النمط؟',
                style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (var i = 0; i < _sequence.length; i++)
                  if (i == _gapIndex)
                    Container(
                      width: 66,
                      height: 66,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.cardAlt,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Text('؟',
                          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                    )
                  else
                    _tileWidget(_sequence[i]),
              ],
            ),
            const SizedBox(height: 26),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (var i = 0; i < _options.length; i++)
                  GestureDetector(
                    onTap: () => _answer(i),
                    child: SizedBox(
                      width: 70,
                      height: 70,
                      child: _tileWidget(
                        _options[i],
                        state: _selected == i ? _optionState : OptionState.idle,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _tileWidget(_Tile tile, {OptionState state = OptionState.idle}) {
    if (tile.kind == _TileKind.number) {
      return Container(
        width: 70,
        height: 70,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.cardAlt,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: state == OptionState.correct
                ? const Color(0xFF34D399)
                : (state == OptionState.wrong
                    ? const Color(0xFFF87171)
                    : AppColors.border),
            width: state == OptionState.idle ? 1 : 2.5,
          ),
        ),
        child: Text(tile.label,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
      );
    }
    return GeoTile(
      shape: tile.shape ?? GeoShape.circle,
      color: tile.color ?? kPalette[0],
      size: 70,
      correct: state == OptionState.correct,
      wrong: state == OptionState.wrong,
    );
  }
}

class _Tile {
  const _Tile({
    this.kind = _TileKind.number,
    this.label = '',
    this.color,
    this.shape,
  });

  final _TileKind kind;
  final String label;
  final Color? color;
  final GeoShape? shape;
}

enum _TileKind { number, color, shape }
