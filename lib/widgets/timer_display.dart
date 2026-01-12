import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/timer_provider.dart';
import '../theme/app_colors.dart';

class TimerDisplay extends ConsumerWidget {
  const TimerDisplay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(timerProvider);
    final elapsed = timerState.elapsed;

    final minutes = elapsed.inMinutes.toString().padLeft(2, '0');
    final seconds = (elapsed.inSeconds % 60).toString().padLeft(2, '0');
    final milliseconds =
        (elapsed.inMilliseconds % 1000).toString().padLeft(3, '0');

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      decoration: BoxDecoration(
        color: AppColors.elevatedSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
        boxShadow: timerState.isRunning
            ? [
                BoxShadow(
                  color: AppColors.ahead.withValues(alpha: 0.05),
                  blurRadius: 30,
                  spreadRadius: 0,
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          // Minutes
          Text(
            minutes,
            style: const TextStyle(
              fontSize: 64,
              fontWeight: FontWeight.w300,
              fontFamily: 'monospace',
              fontFeatures: [
                FontFeature.tabularFigures(),
              ],
              letterSpacing: 2,
              color: AppColors.textPrimary,
            ),
          ),
          const Text(
            ':',
            style: TextStyle(
              fontSize: 56,
              fontWeight: FontWeight.w200,
              color: AppColors.textTertiary,
            ),
          ),
          // Seconds
          Text(
            seconds,
            style: const TextStyle(
              fontSize: 64,
              fontWeight: FontWeight.w300,
              fontFamily: 'monospace',
              fontFeatures: [
                FontFeature.tabularFigures(),
              ],
              letterSpacing: 2,
              color: AppColors.textPrimary,
            ),
          ),
          const Text(
            ':',
            style: TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w200,
              color: AppColors.textTertiary,
            ),
          ),
          // Milliseconds
          Text(
            milliseconds,
            style: const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w300,
              fontFamily: 'monospace',
              fontFeatures: [
                FontFeature.tabularFigures(),
              ],
              letterSpacing: 1,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
