import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/timer_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_animations.dart';

class LapListDisplay extends ConsumerWidget {
  const LapListDisplay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(timerProvider);
    final laps = timerState.laps.reversed.toList(); // Most recent first

    if (laps.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.elevatedSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(
                Icons.flag_outlined,
                size: 16,
                color: AppColors.textTertiary,
              ),
              const SizedBox(width: 6),
              const Text(
                'Laps',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textTertiary,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              Text(
                '${laps.length}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 8),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              physics: const BouncingScrollPhysics(),
              itemCount: laps.length > 5 ? 5 : laps.length, // Show max 5
              itemBuilder: (context, index) {
                final lapIndex = laps.length - index; // Actual lap number
                final lapTime = laps[index];
                final splitTime = index == laps.length - 1
                    ? lapTime
                    : lapTime - laps[index + 1];
                
                // Highlight if this is the fastest split
                final isFastest = index == 0 && laps.length > 1;

                return _LapRow(
                  lapNumber: lapIndex,
                  lapTime: lapTime,
                  splitTime: splitTime,
                  isNewest: index == 0,
                  isFastest: isFastest,
                );
              },
            ),
          ),
          if (laps.length > 5) ...[
            const SizedBox(height: 8),
            Center(
              child: Text(
                '+${laps.length - 5} more laps',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textTertiary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LapRow extends StatelessWidget {
  final int lapNumber;
  final Duration lapTime;
  final Duration splitTime;
  final bool isNewest;
  final bool isFastest;

  const _LapRow({
    required this.lapNumber,
    required this.lapTime,
    required this.splitTime,
    this.isNewest = false,
    this.isFastest = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppAnimations.fast,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: isNewest 
            ? AppColors.interactiveSurface.withValues(alpha: 0.5) 
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          // Lap number
          SizedBox(
            width: 50,
            child: Text(
              'Lap $lapNumber',
              style: TextStyle(
                fontSize: 13,
                fontWeight: isNewest ? FontWeight.w600 : FontWeight.w500,
                color: isNewest 
                    ? AppColors.textPrimary 
                    : AppColors.textSecondary,
              ),
            ),
          ),
          const Spacer(),
          // Lap time
          Text(
            _formatDuration(lapTime),
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'monospace',
              fontFeatures: const [FontFeature.tabularFigures()],
              fontWeight: isNewest ? FontWeight.w600 : FontWeight.w400,
              color: isNewest 
                  ? AppColors.textPrimary 
                  : AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 16),
          // Split time
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: isFastest 
                  ? AppColors.ahead.withValues(alpha: 0.15) 
                  : AppColors.interactiveSurface,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '+${_formatDurationShort(splitTime)}',
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'monospace',
                fontFeatures: const [FontFeature.tabularFigures()],
                color: isFastest 
                    ? AppColors.ahead 
                    : AppColors.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    final milliseconds = duration.inMilliseconds % 1000;

    if (minutes > 0) {
      return '$minutes:${seconds.toString().padLeft(2, '0')}.${milliseconds.toString().padLeft(3, '0')}';
    } else {
      return '${seconds.toString()}.${milliseconds.toString().padLeft(3, '0')}';
    }
  }

  String _formatDurationShort(Duration duration) {
    final seconds = duration.inSeconds;
    final milliseconds = duration.inMilliseconds % 1000;
    
    if (seconds > 0) {
      return '$seconds.${(milliseconds ~/ 10).toString().padLeft(2, '0')}';
    } else {
      return '0.${milliseconds.toString().padLeft(3, '0')}';
    }
  }
}
