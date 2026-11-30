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

class WorkingMemoryScreen extends ConsumerStatefulWidget {
  const WorkingMemoryScreen({super.key});

  @override
  ConsumerState<WorkingMemoryScreen> createState() =>
      _WorkingMemoryScreenState();
}

class _WorkingMemoryScreenState extends ConsumerState<WorkingMemoryScreen> {
  static const String exerciseKey = 'working_memory';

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

  List<int> _items = [];
  bool _watching = true;
  List<({String question, int answer, List<String> options})> _questions = [];
  int _qIndex = 0;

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
    final n = (_level + 1).clamp(2, 6);
    final items = List.generate(n, () => rnd(_rng, 2, 9 + _level * 2));
    final qCount = (_level / 2).clamp(1, 3).round();
    final questions = <({String question, int answer, List<String> options})>[];
    for (var i = 0; i < qCount; i++) {
      final pos = _rng.nextInt(items.length) + 1;
      final answer = items[pos - 1];
      final options = <String>[answer.toString()];
      while (options.length < 4) {
        final d = rnd(_rng, 2, 9 + _level * 2).toString();
        if (!options.contains(d)) options.add(d);
      }
      options.shuffle(_rng);
      questions.add((
        question: 'ما الرقم في الموضع $pos ؟',
        answer: answer,
        options: options,
      ));
    }
    // مهمة مشتتة بين العرض والتذكّر.
    final a = rnd(_rng, 2, 6 + _level);
    final b = rnd(_rng, 2, 6 + _level);
    questions.insert(
      0,
      (
        question: 'مهمة مشتتة: كم ناتج $a + $b ؟',
        answer: a + b,
        options: _optionsFor(a + b, _level),
      ),
    );
    setState(() {
      _items = items;
      _watching = true;
      _qIndex = 0;
      _questions = questions;
    });
    _watchTick();
  }

  List<String> _optionsFor(int answer, int level) {
    final options = <String>[answer.toString()];
    while (options.length < 4) {
      final d = (answer + rnd(_rng, -4 - level, 4 + level)).toString();
      if (!options.contains(d)) options.add(d);
    }
    options.shuffle(_rng);
    return options;
  }

  void _watchTick() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _watching = false);
  }

  void _answer(int optionIndex) {
    if (_watching || _qIndex >= _questions.length) return;
    final q = _questions[_qIndex];
    final ok = optionIndex == q.options.indexOf(q.answer.toString());
    setState(() {
      _total++;
      if (ok) {
        _correct++;
      } else {
        _errors++;
      }
      _qIndex++;
      if (!ok && themeStateOf(context).vibration) {
        HapticFeedback.light();
      }
    });
    if (_qIndex >= _questions.length) {
      _roundComplete();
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

  void _roundComplete() {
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
        title: 'تدريب الذاكرة العاملة',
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
      title: 'الذاكرة العاملة',
      level: _level,
      roundText: 'الجولة ${_round + 1} / $_rounds',
      timerText: _timer.text,
      onSkip: _watching ? null : _skipRound,
      onStop: _finish,
      child: _buildContent(),
    );
  }

  Widget _buildContent() {
    if (_watching) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('احتفظ بهذه الأرقام مؤقتاً…',
                style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 18),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                for (final n in _items)
                  Container(
                    width: 62,
                    height: 62,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.cardAlt,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(n.toString(),
                        style:
                            const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                  ),
              ],
            ),
          ],
        ),
      );
    }
    if (_qIndex >= _questions.length) {
      return const Center(child: CircularProgressIndicator());
    }
    final q = _questions[_qIndex];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.cardAlt,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(q.question,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (var i = 0; i < q.options.length; i++)
                  AnswerOption(
                    label: q.options[i],
                    onTap: () => _answer(i),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
