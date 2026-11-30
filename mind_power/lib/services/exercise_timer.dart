import 'dart:async';

/// مؤقّت جلسة تدريب بسيط يُستخدم في شريط التمارين.
class ExerciseTimer {
  ExerciseTimer({required this.onTick});

  final void Function() onTick;

  Timer? _timer;
  int _elapsed = 0;

  int get elapsed => _elapsed;

  void start() {
    _elapsed = 0;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _elapsed++;
      onTick();
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  String get text => '${_elapsed}ث';
}
