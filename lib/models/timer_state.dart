enum TimerStatus {
  idle,
  running,
  paused,
}

class TimerState {
  final Duration elapsed;
  final TimerStatus status;
  final List<Duration> laps;
  final DateTime? startTime;

  const TimerState({
    required this.elapsed,
    required this.status,
    required this.laps,
    this.startTime,
  });

  const TimerState.initial()
      : elapsed = Duration.zero,
        status = TimerStatus.idle,
        laps = const [],
        startTime = null;

  TimerState copyWith({
    Duration? elapsed,
    TimerStatus? status,
    List<Duration>? laps,
    DateTime? startTime,
  }) {
    return TimerState(
      elapsed: elapsed ?? this.elapsed,
      status: status ?? this.status,
      laps: laps ?? this.laps,
      startTime: startTime ?? this.startTime,
    );
  }

  bool get isRunning => status == TimerStatus.running;
  bool get isIdle => status == TimerStatus.idle;
  bool get isPaused => status == TimerStatus.paused;
  
  int get lapCount => laps.length;
}
