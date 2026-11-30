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

class LogicScreen extends ConsumerStatefulWidget {
  const LogicScreen({super.key});

  @override
  ConsumerState<LogicScreen> createState() => _LogicScreenState();
}

class _LogicScreenState extends ConsumerState<LogicScreen> {
  static const String exerciseKey = 'logic';

  final _rng = Random();
  late final ExerciseTimer _timer;

  static const _names = ['أحمد', 'عمر', 'خالد', 'يوسف', 'علي', 'طارق'];

  int _level = 1;
  int _rounds = 5;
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

  void _nextQuestion() {
    switch (_rng.nextInt(4)) {
      case 0:
        _genEqHalf();
      case 1:
        _genEqDouble();
      case 2:
        _genOrder();
      default:
        _genGroup();
    }
  }

  void _genEqHalf() {
    final x = rnd(_rng, 2, 12 + _level * 3);
    final a = rnd(_rng, 1, 9);
    final b = 2 * x + a;
    _answer = x.toString();
    _options = _optionsAround(x);
    _question = 'نصف عدد زائد $a يساوي $b. ما هو العدد؟';
  }

  void _genEqDouble() {
    final x = rnd(_rng, 2, 12 + _level * 3);
    final a = rnd(_rng, 2, 10);
    final b = 2 * x - a;
    _answer = x.toString();
    _options = _optionsAround(x);
    _question = 'ضعف عدد ناقص $a يساوي $b. ما هو العدد؟';
  }

  List<String> _optionsAround(int x) {
    final options = <String>[x.toString()];
    while (options.length < 4) {
      final d = (x + rnd(_rng, -3 - _level, 3 + _level)).toString();
      if (d.isNotEmpty && !options.contains(d)) options.add(d);
    }
    options.shuffle(_rng);
    return options;
  }

  void _genOrder() {
    final names = <String>[];
    while (names.length < 3) {
      final n = _names[_rng.nextInt(_names.length)];
      if (!names.contains(n)) names.add(n);
    }
    final shuffled = List.of(names)..shuffle(_rng);
    final first = shuffled[0];
    final middle = shuffled[1];
    final last = shuffled[2];
    _answer = middle;
    final distractor = _names.firstWhere((n) => !names.contains(n));
    _options = [middle, first, last, distractor]..shuffle(_rng);
    _question = '$first قبل $middle، و$middle قبل $last. من في المنتصف؟';
  }

  void _genGroup() {
    final pairs = <(String, String)>[
      ('أحمد', 'كرة القدم'),
      ('خالد', 'السباحة'),
      ('يوسف', 'كرة السلة'),
      ('علي', 'الجري'),
      ('طارق', 'الفريسبول'),
    ];
    final (name, activity) = pairs[_rng.nextInt(pairs.length)];
    _answer = name;
    final distractor = _names.firstWhere((n) => n != name);
    final distractor2 =
        _names.firstWhere((n) => n != name && n != distractor);
    _options = [name, distractor, distractor2, _names.firstWhere((n) => n != name && n != distractor && n != distractor2)]
        ..shuffle(_rng);
    _question = '$name يلعب $activity. من الذي يلعب $activity ؟';
  }

  void _answer(int index) {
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
    });
    if (themeStateOf(context).vibration) HapticFeedback.light();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      _optionState = OptionState.idle;
      _selected = -1;
      _round++;
      if (_round >= _rounds) {
        _finish();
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
    if (_round >= _rounds) {
      _finish();
    } else {
      _nextQuestion();
    }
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
        title: 'تدريب المنطق وحل الألغاز',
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
      title: 'المنطق وحل الألغاز',
      level: _level,
      roundText: 'السؤال ${_round + 1} / $_rounds',
      timerText: _timer.text,
      onSkip: _skipRound,
      onStop: _finish,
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
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 22),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (var i = 0; i < _options.length; i++)
                    AnswerOption(
                      label: _options[i],
                      onTap: () => _answer(i),
                      state: _selected == i ? _optionState : OptionState.idle,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
