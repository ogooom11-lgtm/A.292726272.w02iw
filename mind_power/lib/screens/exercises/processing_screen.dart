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

class ProcessingScreen extends StatefulWidget {
  const ProcessingScreen({super.key});

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen> {
  static const String exerciseKey = 'processing';

  final _rng = Random();
  late final ExerciseTimer _timer;

  static const _wordColors = <String, Color>{
    'أحمر': Color(0xFFF87171),
    'أزرق': Color(0xFF2FB6FF),
    'أخضر': Color(0xFF34D399),
    'أصفر': Color(0xFFFBBF24),
  };

  static const kPalette = <Color>[
    Color(0xFFF87171),
    Color(0xFF2FB6FF),
    Color(0xFF34D399),
    Color(0xFFFBBF24),
    Color(0xFFA78BFA),
  ];

  int _level = 1;
  int _rounds = 5;
  int _sessionStart = 0;
  int _round = 0;
  int _total = 0;
  int _correct = 0;
  int _errors = 0;
  int _skipped = 0;
  int _sessionMs = 0;
  int _qStart = 0;

  String _question = '';
  List<String> _options = [];
  bool _answer = false;
  Color? _ink;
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
      _sessionMs = 0;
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
    _qStart = DateTime.now().millisecondsSinceEpoch;
    String question;
    List<String> options;
    bool expected;
    Color? ink;
    switch (_rng.nextInt(3)) {
      case 0:
        final n = rnd(_rng, 2, 9 + _level * 2);
        question = 'هل العدد $n زوجي أم فردي؟';
        options = ['زوجي', 'فردي'];
        expected = n.isEven;
      case 1:
        final a = rnd(_rng, 1, 9 + _level * 2);
        final b = rnd(_rng, 1, 9 + _level * 2);
        while (b == a) {
          b = rnd(_rng, 1, 9 + _level * 2);
        }
        question = 'أي العددين أكبر: $a أم $b ؟';
        options = [a.toString(), b.toString()];
        expected = a > b;
      default:
        final entry = _wordColors.entries.elementAt(_rng.nextInt(_wordColors.length));
        ink = kPalette[_rng.nextInt(kPalette.length)];
        question = entry.key;
        options = ['يطابق', 'لا يطابق'];
        expected = ink == entry.value;
    }
    setState(() {
      _question = question;
      _options = List.of(options);
      _answer = expected;
      _ink = ink;
      _optionState = OptionState.idle;
      _selected = -1;
    });
  }

  void _selectAnswer(int index) {
    if (_optionState != OptionState.idle) return;
    final expectedIndex = _answer ? 0 : 1;
    final ok = index == expectedIndex;
    _sessionMs += DateTime.now().millisecondsSinceEpoch - _qStart;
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
    if (themeStateOf(context).vibration) HapticFeedback.lightImpact();
    Future.delayed(const Duration(milliseconds: 500), () {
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
      timeMs > 0 ? timeMs : _sessionMs,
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
        title: 'تدريب سرعة المعالجة',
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
    final isWord = _wordColors.containsKey(_question);
    return ExerciseShell(
      title: 'سرعة المعالجة',
      level: _level,
      roundText: 'السؤال ${_round + 1} / $_rounds',
      timerText: _timer.text,
      onSkip: _skipRound,
      onStop: _finish,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              decoration: BoxDecoration(
                color: AppColors.cardAlt,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                _question,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: isWord ? _ink : AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 24),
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
    );
  }
}
