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

class MemorySequenceScreen extends ConsumerStatefulWidget {
  const MemorySequenceScreen({super.key});

  @override
  ConsumerState<MemorySequenceScreen> createState() =>
      _MemorySequenceScreenState();
}

enum _ItemKind { number, color, shape }

class _Item {
  const _Item({required this.kind, this.label = '', this.color, this.shape});

  final _ItemKind kind;
  final String label;
  final Color? color;
  final GeoShape? shape;

  bool sameAs(_Item other) {
    if (kind != other.kind) return false;
    if (kind == _ItemKind.number) return label == other.label;
    if (kind == _ItemKind.color) return color == other.color;
    return shape == other.shape;
  }
}

class _MemorySequenceScreenState extends ConsumerState<MemorySequenceScreen> {
  static const String exerciseKey = 'memory_sequence';

  final _rng = Random();
  late final ExerciseTimer _timer;

  int _level = 1;
  int _rounds = 5;
  int _sessionStart = 0;
  int _round = 0;
  int _total = 0;
  int _correct = 0;
  int _errors = 0;
  int _roundErrors = 0;
  int _skipped = 0;

  List<_Item> _seq = [];
  List<int> _placed = [];
  final Set<int> _wrongIdx = {};
  int _expected = 0;
  bool _watching = true;
  bool _done = false;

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
      _done = false;
    });
    _timer.start();
    _startRound();
  }

  void _startRound() {
    setState(() {
      _watching = true;
      _placed = [];
      _wrongIdx.clear();
      _roundErrors = 0;
      _expected = 0;
      _seq = List.generate(
        (_level + 2).clamp(4, 10),
        (_) => _genItem(),
      );
    });
    _watchTick();
  }

  void _watchTick() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _watching = false);
  }

  _Item _genItem() {
    switch (_rng.nextInt(3)) {
      case 0:
        return _Item(
            kind: _ItemKind.number,
            label: rnd(_rng, 1, 9 + _level * 3).toString());
      case 1:
        return _Item(
            kind: _ItemKind.color,
            color: kPalette[_rng.nextInt(kPalette.length)]);
      default:
        return _Item(
            kind: _ItemKind.shape,
            shape: GeoShape.values[_rng.nextInt(GeoShape.values.length)]);
    }
  }

  void _tapItem(int index) {
    if (_watching || _expected >= _seq.length || _wrongIdx.contains(index)) return;
    final ok = _seq[index].sameAs(_seq[_expected]);
    if (ok) {
      setState(() {
        _expected++;
        _placed.add(index);
      });
      if (_expected == _seq.length) {
        _completeRound();
      }
    } else {
      setState(() {
        _roundErrors++;
        _errors++;
        _wrongIdx.add(index);
        _placed.add(index);
      });
      if (themeStateOf(context).vibration) HapticFeedback.light();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('خطأ — حاول مجدداً')));
    }
  }

  void _skipRound() {
    if (_watching) return;
    setState(() {
      _skipped++;
      _round++;
    });
    _proceed();
  }

  void _completeRound() {
    setState(() {
      _total += _seq.length;
      _correct += _seq.length - _roundErrors;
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
        title: 'تدريب الذاكرة قصيرة المدى',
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
      title: 'الذاكرة قصيرة المدى',
      level: _level,
      roundText: 'الجولة ${_round + 1} / $_rounds',
      timerText: _timer.text,
      onSkip: _watching ? null : _skipRound,
      onStop: _done ? null : _finish,
      child: _buildContent(),
    );
  }

  Widget _buildContent() {
    if (_done) {
      return const Center(child: Text('انتهى التدريب'));
    }
    if (_watching) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('تذكّر التسلسل جيداً…',
                style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (var i = 0; i < _seq.length; i++)
                  _tile(_seq[i], i, watching: true),
              ],
            ),
          ],
        ),
      );
    }
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('أعد التسلسل بالترتيب نفسه',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (var i = 0; i < _seq.length; i++)
                GestureDetector(
                  onTap: () => _tapItem(i),
                  child: _tile(
                    _seq[i],
                    i,
                    watching: false,
                    selected: _placed.contains(i),
                    correct: _placed.contains(i) && !_wrongIdx.contains(i),
                    wrong: _wrongIdx.contains(i),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tile(_Item item, int index,
      {bool watching = false,
      bool selected = false,
      bool correct = false,
      bool wrong = false}) {
    final size = 68.0;
    if (item.kind == _ItemKind.number) {
      return Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.cardAlt,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: correct
                ? const Color(0xFF34D399)
                : (wrong
                    ? const Color(0xFFF87171)
                    : AppColors.border),
            width: selected ? 2.5 : 1,
          ),
        ),
        child: Text(item.label,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
      );
    }
    return GeoTile(
      shape: item.shape ?? GeoShape.circle,
      color: item.color ?? kPalette[0],
      size: size,
      selected: selected,
      correct: correct,
      wrong: wrong,
    );
  }
}
