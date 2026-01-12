import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_vibrate/flutter_vibrate.dart';
import '../models/attempt.dart';
import '../models/lap.dart';
import '../models/topic.dart';
import '../providers/timer_provider.dart';
import '../providers/topic_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_animations.dart';
import '../widgets/timer_display.dart';
import '../widgets/ghost_indicator.dart';
import '../widgets/lap_list_display.dart';
import '../widgets/animated_button.dart';
import 'topics_screen.dart';
import 'records_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _celebrationController;
  bool _showCelebration = false;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    _celebrationController = AnimationController(
      vsync: this,
      duration: AppAnimations.extended,
    );
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    _celebrationController.dispose();
    super.dispose();
  }

  void _triggerCelebration() {
    setState(() => _showCelebration = true);
    _celebrationController.forward(from: 0).then((_) {
      setState(() => _showCelebration = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final timerState = ref.watch(timerProvider);
    final selectedTopic = ref.watch(selectedTopicProvider);

    return Scaffold(
      backgroundColor: AppColors.baseBackground,
      body: SafeArea(
        child: Stack(
          children: [
            // Main content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  
                  // Header
                  _buildHeader(context, selectedTopic),
                  
                  const Spacer(flex: 1),

                  // Topic name
                  if (selectedTopic != null) ...[
                    Text(
                      selectedTopic.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Timer Display
                  const TimerDisplay(),
                  const SizedBox(height: 24),

                  // Ghost Indicator
                  if (selectedTopic != null && 
                      (timerState.isRunning || timerState.elapsed > Duration.zero)) ...[
                    GhostIndicator(
                      elapsed: timerState.elapsed,
                      targetRecord: selectedTopic.targetRecord,
                    ),
                    const SizedBox(height: 32),
                  ] else ...[
                    const SizedBox(height: 56), // Placeholder space
                  ],

                  // Primary Action Button
                  SizedBox(
                    width: double.infinity,
                    child: AnimatedButton.primary(
                      onPressed: selectedTopic == null
                          ? null
                          : () {
                              Vibrate.feedback(FeedbackType.medium);
                              if (timerState.isRunning) {
                                ref.read(timerProvider.notifier).stop();
                                _showStopDialog(context, ref, selectedTopic);
                              } else {
                                ref.read(timerProvider.notifier).start();
                              }
                            },
                      backgroundColor: timerState.isRunning
                          ? AppColors.behind
                          : AppColors.ahead,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            timerState.isRunning 
                                ? Icons.stop_rounded 
                                : Icons.play_arrow_rounded,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          Text(timerState.isRunning ? 'STOP' : 'START'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Secondary Actions
                  Row(
                    children: [
                      Expanded(
                        child: AnimatedButton.secondary(
                          onPressed: timerState.isRunning
                              ? () {
                                  Vibrate.feedback(FeedbackType.light);
                                  ref.read(timerProvider.notifier).addLap();
                                }
                              : null,
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.flag_outlined, size: 18),
                              SizedBox(width: 6),
                              Text('LAP'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AnimatedButton.secondary(
                          onPressed: !timerState.isIdle
                              ? () {
                                  Vibrate.feedback(FeedbackType.light);
                                  ref.read(timerProvider.notifier).reset();
                                }
                              : null,
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.refresh_rounded, size: 18),
                              SizedBox(width: 6),
                              Text('RESET'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),

                  // Lap List
                  if (timerState.laps.isNotEmpty) 
                    const Expanded(
                      flex: 2,
                      child: LapListDisplay(),
                    )
                  else
                    const Spacer(flex: 2),

                  // Footer with record info
                  if (selectedTopic != null) ...[
                    _buildFooter(selectedTopic),
                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
            
            // Celebration overlay
            if (_showCelebration)
              _buildCelebrationOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Topic? selectedTopic) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Topics button
        AnimatedButton.ghost(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const TopicsScreen()),
            );
          },
          child: const Row(
            children: [
              Icon(Icons.grid_view_rounded, size: 18),
              SizedBox(width: 6),
              Text('Topics'),
            ],
          ),
        ),
        
        // App title
        const Text(
          'GHOST RUNNER',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.textTertiary,
            letterSpacing: 2,
          ),
        ),
        
        // Records button
        AnimatedButton.ghost(
          onPressed: selectedTopic != null
              ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RecordsScreen(topic: selectedTopic),
                    ),
                  );
                }
              : null,
          child: const Row(
            children: [
              Icon(Icons.history_rounded, size: 18),
              SizedBox(width: 6),
              Text('Records'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(Topic topic) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.elevatedSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildFooterStat(
            label: 'TARGET',
            value: _formatDuration(topic.targetRecord),
          ),
          Container(
            width: 1,
            height: 30,
            color: AppColors.border,
          ),
          _buildFooterStat(
            label: 'BEST',
            value: topic.currentBest != null
                ? _formatDuration(topic.currentBest!)
                : '--:--:---',
            valueColor: topic.currentBest != null 
                ? AppColors.personalBest 
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildFooterStat({
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColors.textTertiary,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontFamily: 'monospace',
            color: valueColor ?? AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildCelebrationOverlay() {
    return AnimatedBuilder(
      animation: _celebrationController,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.5,
              colors: [
                AppColors.recordBeaten.withValues(
                  alpha: 0.2 * (1 - _celebrationController.value),
                ),
                Colors.transparent,
              ],
            ),
          ),
        );
      },
    );
  }

  void _showStopDialog(BuildContext context, WidgetRef ref, Topic selectedTopic) {
    final timerState = ref.read(timerProvider);
    final beatRecord = timerState.elapsed < selectedTopic.targetRecord;

    if (beatRecord) {
      Vibrate.feedback(FeedbackType.success);
      _triggerCelebration();
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.elevatedSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: beatRecord ? AppColors.recordBeaten : AppColors.border,
            width: beatRecord ? 2 : 1,
          ),
        ),
        title: Row(
          children: [
            if (beatRecord) ...[
              const Icon(
                Icons.emoji_events,
                color: AppColors.recordBeaten,
                size: 28,
              ),
              const SizedBox(width: 10),
            ],
            Text(
              beatRecord ? 'New Record!' : 'Run Complete',
              style: TextStyle(
                color: beatRecord ? AppColors.recordBeaten : AppColors.textPrimary,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Final Time',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textTertiary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatDuration(timerState.elapsed),
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w500,
                fontFamily: 'monospace',
                color: beatRecord ? AppColors.recordBeaten : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              beatRecord
                  ? '${_formatDurationShort((selectedTopic.targetRecord - timerState.elapsed).abs())} faster than target!'
                  : '${_formatDurationShort((timerState.elapsed - selectedTopic.targetRecord).abs())} behind target',
              style: TextStyle(
                fontSize: 14,
                color: beatRecord ? AppColors.ahead : AppColors.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(timerProvider.notifier).reset();
            },
            child: const Text(
              'Discard',
              style: TextStyle(color: AppColors.textTertiary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _saveAttempt(ref, selectedTopic, timerState);
            },
            child: Text(
              'Save',
              style: TextStyle(
                color: beatRecord ? AppColors.recordBeaten : AppColors.ahead,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveAttempt(
      WidgetRef ref, Topic topic, dynamic timerState) async {
    const uuid = Uuid();

    final laps = <Lap>[];
    for (int i = 0; i < timerState.laps.length; i++) {
      final lapTime = timerState.laps[i] as Duration;
      final splitTime = i == 0 ? lapTime : lapTime - (timerState.laps[i - 1] as Duration);
      laps.add(Lap(
        lapNumber: i + 1,
        lapTime: lapTime,
        splitTime: splitTime,
      ));
    }

    final attempt = Attempt.create(
      id: uuid.v4(),
      topicId: topic.id,
      finalTime: timerState.elapsed,
      timestamp: DateTime.now(),
      targetRecord: topic.targetRecord,
      laps: laps,
    );

    await ref.read(topicProvider.notifier).addAttempt(attempt);
    ref.read(timerProvider.notifier).reset();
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
}
