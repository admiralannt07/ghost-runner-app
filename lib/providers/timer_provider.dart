import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/timer_state.dart';

class TimerNotifier extends Notifier<TimerState> {
  Timer? _timer;
  DateTime? _startTime;
  Duration _accumulatedTime = Duration.zero;

  @override
  TimerState build() {
    ref.onDispose(() {
      _timer?.cancel();
    });
    return const TimerState.initial();
  }

  void start() {
    if (state.isRunning) return;

    _startTime = DateTime.now();
    state = state.copyWith(
      status: TimerStatus.running,
      startTime: _startTime,
    );

    // Update at 60 FPS (16.67ms per frame)
    _timer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (_startTime != null) {
        final now = DateTime.now();
        final newElapsed = _accumulatedTime + now.difference(_startTime!);
        state = state.copyWith(elapsed: newElapsed);
      }
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;

    if (state.isRunning) {
      _accumulatedTime = state.elapsed;
    }

    state = state.copyWith(status: TimerStatus.paused);
  }

  void reset() {
    _timer?.cancel();
    _timer = null;
    _startTime = null;
    _accumulatedTime = Duration.zero;

    state = const TimerState.initial();
  }

  void addLap() {
    if (!state.isRunning) return;

    // Prevent laps within 100ms of each other
    if (state.laps.isNotEmpty) {
      final lastLap = state.laps.last;
      if (state.elapsed.inMilliseconds - lastLap.inMilliseconds < 100) {
        return;
      }
    }

    // Maximum 999 laps
    if (state.lapCount >= 999) return;

    final newLaps = [...state.laps, state.elapsed];
    state = state.copyWith(laps: newLaps);
  }
}

// Provider using modern Riverpod 3.x API
final timerProvider = NotifierProvider<TimerNotifier, TimerState>(() {
  return TimerNotifier();
});
