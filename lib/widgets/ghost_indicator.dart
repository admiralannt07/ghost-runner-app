import 'package:flutter/material.dart';
import 'package:flutter_vibrate/flutter_vibrate.dart';
import '../theme/app_colors.dart';
import '../theme/app_animations.dart';

class GhostIndicator extends StatefulWidget {
  final Duration elapsed;
  final Duration targetRecord;

  const GhostIndicator({
    super.key,
    required this.elapsed,
    required this.targetRecord,
  });

  @override
  State<GhostIndicator> createState() => _GhostIndicatorState();
}

class _GhostIndicatorState extends State<GhostIndicator>
    with SingleTickerProviderStateMixin {
  bool _wasAhead = true;
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: AppAnimations.slow,
    );
    _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(GhostIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);

    final isAhead = widget.elapsed < widget.targetRecord;

    // Trigger haptic feedback and glow pulse on state change
    if (_wasAhead != isAhead) {
      Vibrate.feedback(FeedbackType.medium);
      _glowController.forward(from: 0).then((_) {
        _glowController.reverse();
      });
      _wasAhead = isAhead;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAhead = widget.elapsed < widget.targetRecord;
    final delta = (widget.targetRecord - widget.elapsed).abs();

    final indicatorColor = isAhead ? AppColors.ahead : AppColors.behind;
    final glowColor = isAhead ? AppColors.aheadGlow : AppColors.behindGlow;

    final deltaSeconds = (delta.inMilliseconds / 1000).toStringAsFixed(3);
    final message = isAhead ? '${deltaSeconds}s ahead' : '${deltaSeconds}s behind';

    // Calculate progress (how far into the target we are)
    final progress = widget.targetRecord.inMilliseconds > 0
        ? (widget.elapsed.inMilliseconds / widget.targetRecord.inMilliseconds)
            .clamp(0.0, 1.0)
        : 0.0;

    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.elevatedSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Color.lerp(
                AppColors.border,
                indicatorColor,
                _glowAnimation.value * 0.5,
              )!,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: glowColor.withValues(
                  alpha: glowColor.a * (0.3 + _glowAnimation.value * 0.5),
                ),
                blurRadius: 20 + (_glowAnimation.value * 20),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Column(
            children: [
              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: SizedBox(
                  height: 8,
                  child: Stack(
                    children: [
                      // Background
                      Container(
                        width: double.infinity,
                        color: AppColors.interactiveSurface,
                      ),
                      // Progress fill
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 100),
                        width: MediaQuery.of(context).size.width * 0.7 * progress,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              indicatorColor.withValues(alpha: 0.8),
                              indicatorColor,
                            ],
                          ),
                        ),
                      ),
                      // Target marker
                      Positioned(
                        left: MediaQuery.of(context).size.width * 0.7 - 4,
                        top: 0,
                        bottom: 0,
                        child: Container(
                          width: 2,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Delta text
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isAhead ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                    size: 18,
                    color: indicatorColor,
                  ),
                  const SizedBox(width: 6),
                  AnimatedDefaultTextStyle(
                    duration: AppAnimations.fast,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'monospace',
                      color: indicatorColor,
                      letterSpacing: 0.5,
                    ),
                    child: Text(message),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
