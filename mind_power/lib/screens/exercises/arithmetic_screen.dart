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

class ArithmeticScreen extends StatefulWidget {
  const ArithmeticScreen({super.key});

  @override
  State<ArithmeticScreen> createState() => _ArithmeticScreenState();
}

enum _Mode {
  add,
  sub,
  mul,
  div,
  percent,
  fraction,
  estimate,
  chain,
}

class _ArithmeticScreenState extends State<ArithmeticScreen> {
  static const String exerciseKey = 'arithmetic';

  final _rng = Random();
  late final ExerciseTimer _timer;
  Timer? _countdown;

  int _level = 1;
  int _rounds = 5;
  bool _timed = false;
  int _left = 10;
  _Mode? _mode;

  int _sessionStart = 0;
  int _round = 0;
  int _total = 0;
  int _correct = 0;
  int _errors = 0;
  int _skipped = 0;

  String _question = '';
  List<String> _options = [];
  String _answer = '';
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
      _total = 0;
      _correct = 0;
      _errors = 0;
      _skipped = 0;
    });
    _timer.start();
    _nextQuestion();
  }

  ({String question, String answer, List<String> options}) _gen() {
    final m = _mode ?? _Mode.values[_rng.nextInt(_Mode.values.length)];
    final L = _level;
    switch (m) {
      case _Mode.add:
        final a = rnd(_rng, 1, 9 + L * 2);
        final b = rnd(_rng, 1, 9 + L * 2);
        return (question: '$a + $b = ؟', answer: (a + b).toString(), options: _intOptions(a + b, L));
      case _Mode.sub:
        final a = rnd(_rng, 10, 9 + L * 3);
        final b = rnd(_rng, 1, a - 1);
        return (question: '$a − $b = ؟', answer: (a - b).toString(), options: _intOptions(a - b, L));
      case _Mode.mul:
        final a = rnd(_rng, 2, 6 + L);
        final b = rnd(_rng, 2, 6 + L);
        return (question: '$a × $b = ؟', answer: (a * b).toString(), options: _intOptions(a * b, L));
      case _Mode.div:
        final k = rnd(_rng, 2, 6);
        final a = k * rnd(_rng, 2, 8 + L);
        return (question: '$a ÷ $k = ؟', answer: (a / k).round().toString(), options: _intOptions((a / k).round(), L));
      case _Mode.percent:
        // x * p / 100 = ans — نختار p ثم نحسب x لضمان عدد صحيح.
        for (var attempt = 0; attempt < 20; attempt++) {
          final p = [10, 20, 25, 50][_rng.nextInt(4)];
          final ans = rnd(_rng, 2, 15 + L * 3);
          final x = ans * 100 / p;
          if (x <= x.roundToDouble() && (x - x.roundToDouble()).abs() < 1e-9) {
            final xi = x.round();
            if (xi >= 10 && xi <= 50 + L * 5) {
              return (
                question: 'ما هو $p% من $xi ؟',
                answer: ans.toString(),
                options: _intOptions(ans, L),
              );
            }
          }
        }
        return (question: 'ما هو 10% من 50 ؟', answer: '5', options: _intOptions(5, L));
      case _Mode.fraction:
        final d = rnd(_rng, 2, 6);
        final a = rnd(_rng, 1, d - 1);
        final c = rnd(_rng, 1, d - a);
        return (
          question: '$a/$d + $c/$d = ؟',
          answer: '${a + c}/$d',
          options: _fractionOptions(a + c, d, L),
        );
      case _Mode.estimate:
        final a = rnd(_rng, 11, 30 + L * 5);
        final b = rnd(_rng, 11, 30 + L * 5);
        final ans = a * b;
        return (
          question: 'اختر أقرب إجابة لـ $a × $b ؟',
          answer: ans.toString(),
          options: _nearOptions(ans, L),
        );
      case _Mode.chain:
        final a = rnd(_rng, 2, 6);
        final b = rnd(_rng, 2, 6 + L);
        return (
          question: 'ابدأ بـ $a، أضف $b، ثم اضرب الناتج في 2. النتيجة؟',
          answer: (2 * (a + b)).toString(),
          options: _intOptions(2 * (a + b), L),
        );
    }
  }

  List<String> _intOptions(int ans, int level) {
    final options = <String>[ans.toString()];
    while (options.length < 4) {
      final d = (ans + rnd(_rng, -4 - level, 4 + level)).toString();
      if (!options.contains(d)) options.add(d);
    }
    options.shuffle(_rng);
    return options;
  }

  List<String> _fractionOptions(int num, int den, int level) {
    final options = <String>['${num}/$den'];
    while (options.length < 4) {
      final d = rnd(_rng, 2, 6 + level);
      final n = rnd(_rng, 1, d);
      final s = '$n/$d';
      if (!options.contains(s)) options.add(s);
    }
    options.shuffle(_rng);
    return options;
  }

  List<String> _nearOptions(int ans, int level) {
    final spread = (ans * 0.15).round() + level;
    final options = <String>[ans.toString()];
    while (options.length < 4) {
      final d = (ans + rnd(_rng, -spread, spread)).toString();
      if (!options.contains(d)) options.add(d);
    }
    options.shuffle(_rng);
    return options;
  }

  void _nextQuestion() {
    final g = _gen();
    setState(() {
      _question = g.question;
      _options = g.options;
      _answer = g.answer;
      _optionState = OptionState.idle;
      _selected = -1;
    });
    _countdown?.cancel();
    if (_timed) {
      _left = 10;
      _countdown = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() {
          _left--;
          if (_left <= 0) {
            _countdown?.cancel();
            _countdown = null;
            _wrongAnswer();
          }
        });
      });
    }
  }

  void _wrongAnswer() {
    if (_optionState != OptionState.idle) return;
    setState(() {
      _selected = -1;
      _optionState = OptionState.wrong;
      _total++;
      _errors++;
    });
    if (themeStateOf(context).vibration) HapticFeedback.lightImpact();
    Future.delayed(const Duration(milliseconds: 800), _proceed);
  }

  void _selectAnswer(int index) {
    if (_optionState != OptionState.idle) return;
    final ok = _options[index] == _answer;
    setState(() {
      _selected = index;
      _optionState = ok ? OptionState.correct : OptionState.wrong;
      _total++;
      if (ok) {
        _correct++;
      } else {
        _errors++;
      }
      _left = 10;
    });
    _countdown?.cancel();
    _countdown = null;
    if (themeStateOf(context).vibration) HapticFeedback.lightImpact();
    Future.delayed(Duration(milliseconds: ok ? 450 : 900), _proceed);
  }

  void _proceed() {
    if (!mounted) return;
    setState(() {
      _optionState = OptionState.idle;
      _selected = -1;
      _round++;
    });
    if (_round >= _rounds) {
      _finish();
    } else {
      _nextQuestion();
    }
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

  Future<void> _finish() async {
    _timer.stop();
    _countdown?.cancel();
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
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => ExerciseSummaryDialog(
        result: outcome.result,
        levelBefore: outcome.levelBefore,
        levelAfter: outcome.levelAfter,
        title: 'تدريب الحساب الذهني',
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
    _countdown?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExerciseShell(
      title: 'الحساب الذهني',
      level: _level,
      roundText: _timed ? 'الباقي $_left ث' : 'السؤال ${_round + 1} / $_rounds',
      timerText: _timer.text,
      onSkip: _skipRound,
      onStop: _finish,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _modeChip('عشوائي', _mode == null, () => setState(() => _mode = null)),
                for (final m in _Mode.values)
                  _modeChip(_modeLabel(m), _mode == m, () => setState(() => _mode = m)),
                _modeChip(_timed ? 'تحدٍّ زمني ✓' : 'تحدٍّ زمني', _timed,
                    () => setState(() {
                          _timed = !_timed;
                          _countdown?.cancel();
                          _countdown = null;
                        })),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.cardAlt,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(_question,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(height: 22),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (var i = 0; i < _options.length; i++)
                          AnswerOption(
                            label: _options[i],
                            onTap: () => _selectAnswer(i),
                            state: _selected == i ? _optionState : OptionState.idle,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeChip(String label, bool selected, VoidCallback onTap) {
    final accent = accentColorOf(themeStateOf(context).accent);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.16) : AppColors.cardAlt,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: selected ? accent.withValues(alpha: 0.6) : AppColors.border,
              width: 1),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                color: selected ? accent : AppColors.textSecondary)),
      ),
    );
  }

  String _modeLabel(_Mode m) {
    switch (m) {
      case _Mode.add:
        return 'جمع';
      case _Mode.sub:
        return 'طرح';
      case _Mode.mul:
        return 'ضرب';
      case _Mode.div:
        return 'قسمة';
      case _Mode.percent:
        return 'نسب %';
      case _Mode.fraction:
        return 'كسور';
      case _Mode.estimate:
        return 'تقدير';
      case _Mode.chain:
        return 'سلاسل';
    }
  }
}
