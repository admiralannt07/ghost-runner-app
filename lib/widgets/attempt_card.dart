import 'package:flutter/material.dart';
import '../models/attempt.dart';
import '../theme/app_colors.dart';
import '../theme/app_animations.dart';

/// Card widget displaying a single attempt record
/// 
/// Visual differentiation:
/// - Record beaten: Cyan border with trophy icon
/// - Failed attempt: Subtle border, no icon
class AttemptCard extends StatefulWidget {
  final Attempt attempt;
  final VoidCallback? onTap;

  const AttemptCard({
    super.key,
    required this.attempt,
    this.onTap,
  });

  @override
  State<AttemptCard> createState() => _AttemptCardState();
}

class _AttemptCardState extends State<AttemptCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final attempt = widget.attempt;
    final isRecord = attempt.beatRecord;
    
    return AnimatedContainer(
      duration: AppAnimations.standard,
      curve: AppAnimations.defaultCurve,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.elevatedSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isRecord ? AppColors.recordBeaten : AppColors.border,
          width: isRecord ? 2 : 1,
        ),
        boxShadow: isRecord
            ? [
                BoxShadow(
                  color: AppColors.recordGlow,
                  blurRadius: 12,
                  spreadRadius: 0,
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (attempt.laps.isNotEmpty) {
              setState(() => _isExpanded = !_isExpanded);
            }
            widget.onTap?.call();
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row
                Row(
                  children: [
                    // Status badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isRecord
                            ? AppColors.recordBeaten.withValues(alpha: 0.15)
                            : AppColors.interactiveSurface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isRecord) ...[
                            const Icon(
                              Icons.emoji_events,
                              size: 14,
                              color: AppColors.recordBeaten,
                            ),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            isRecord ? 'NEW RECORD' : 'ATTEMPT',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                              color: isRecord
                                  ? AppColors.recordBeaten
                                  : AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    // Timestamp
                    Text(
                      _formatDate(attempt.timestamp),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Time display
                Text(
                  _formatDuration(attempt.finalTime),
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'monospace',
                    color: isRecord 
                        ? AppColors.recordBeaten 
                        : AppColors.textPrimary,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                
                // Improvement info
                if (attempt.improvement != null) ...[
                  Row(
                    children: [
                      Icon(
                        isRecord ? Icons.arrow_upward : Icons.arrow_downward,
                        size: 14,
                        color: isRecord ? AppColors.ahead : AppColors.behind,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${_formatDurationShort(attempt.improvement!.abs())} ${isRecord ? 'ahead' : 'behind'}',
                        style: TextStyle(
                          fontSize: 13,
                          color: isRecord ? AppColors.ahead : AppColors.behind,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (attempt.targetAtTime != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          '(target: ${_formatDuration(attempt.targetAtTime!)})',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
                
                // Laps section (expandable)
                if (attempt.laps.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () => setState(() => _isExpanded = !_isExpanded),
                    child: Row(
                      children: [
                        AnimatedRotation(
                          turns: _isExpanded ? 0.25 : 0,
                          duration: AppAnimations.fast,
                          child: const Icon(
                            Icons.chevron_right,
                            size: 18,
                            color: AppColors.textTertiary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${attempt.laps.length} lap${attempt.laps.length > 1 ? 's' : ''} recorded',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedCrossFade(
                    firstChild: const SizedBox.shrink(),
                    secondChild: Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Column(
                        children: attempt.laps.map((lap) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Lap ${lap.lapNumber}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  _formatDuration(lap.lapTime),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontFamily: 'monospace',
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  '+${_formatDurationShort(lap.splitTime)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'monospace',
                                    color: AppColors.textTertiary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    crossFadeState: _isExpanded
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    duration: AppAnimations.standard,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    final milliseconds =
        (duration.inMilliseconds % 1000).toString().padLeft(3, '0');
    return '$minutes:$seconds:$milliseconds';
  }

  String _formatDurationShort(Duration duration) {
    final seconds = duration.inSeconds;
    final milliseconds = duration.inMilliseconds % 1000;
    return '$seconds.${milliseconds.toString().padLeft(3, '0')}s';
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(date.year, date.month, date.day);
    
    String dateStr;
    if (dateOnly == today) {
      dateStr = 'Today';
    } else if (dateOnly == today.subtract(const Duration(days: 1))) {
      dateStr = 'Yesterday';
    } else {
      dateStr = '${date.day}/${date.month}/${date.year}';
    }
    
    final time = '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    return '$dateStr • $time';
  }
}
