import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_animations.dart';

/// Animated button with press feedback
/// 
/// Provides consistent micro-animation on press:
/// - Scale to 0.95 on press
/// - Spring back on release
/// - Haptic feedback (optional)
class AnimatedButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final bool isLarge;

  const AnimatedButton({
    super.key,
    required this.child,
    this.onPressed,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.borderRadius = 12,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    this.isLarge = false,
  });

  /// Factory for primary action buttons (Start/Stop)
  factory AnimatedButton.primary({
    Key? key,
    required Widget child,
    VoidCallback? onPressed,
    Color? backgroundColor,
  }) {
    return AnimatedButton(
      key: key,
      onPressed: onPressed,
      backgroundColor: backgroundColor ?? AppColors.ahead,
      foregroundColor: AppColors.baseBackground,
      borderRadius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      isLarge: true,
      child: child,
    );
  }

  /// Factory for secondary action buttons (Lap/Reset)
  factory AnimatedButton.secondary({
    Key? key,
    required Widget child,
    VoidCallback? onPressed,
  }) {
    return AnimatedButton(
      key: key,
      onPressed: onPressed,
      backgroundColor: AppColors.interactiveSurface,
      foregroundColor: AppColors.textSecondary,
      borderColor: AppColors.border,
      child: child,
    );
  }

  /// Factory for ghost/text buttons
  factory AnimatedButton.ghost({
    Key? key,
    required Widget child,
    VoidCallback? onPressed,
  }) {
    return AnimatedButton(
      key: key,
      onPressed: onPressed,
      backgroundColor: Colors.transparent,
      foregroundColor: AppColors.textSecondary,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: child,
    );
  }

  @override
  State<AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<AnimatedButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppAnimations.fast,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: AppAnimations.buttonPressed,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: AppAnimations.quickOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.onPressed == null) return;
    setState(() => _isPressed = true);
    _controller.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.onPressed == null) return;
    setState(() => _isPressed = false);
    _controller.reverse();
    widget.onPressed?.call();
  }

  void _handleTapCancel() {
    if (widget.onPressed == null) return;
    setState(() => _isPressed = false);
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onPressed == null;
    final bgColor = isDisabled
        ? AppColors.interactiveSurface.withValues(alpha: 0.5)
        : (widget.backgroundColor ?? AppColors.interactiveSurface);
    final fgColor = isDisabled
        ? AppColors.textTertiary
        : (widget.foregroundColor ?? AppColors.textPrimary);

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: AnimatedContainer(
              duration: AppAnimations.micro,
              padding: widget.padding,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(widget.borderRadius),
                border: widget.borderColor != null
                    ? Border.all(color: widget.borderColor!, width: 1)
                    : null,
                boxShadow: _isPressed && !isDisabled
                    ? [
                        BoxShadow(
                          color: bgColor.withValues(alpha: 0.3),
                          blurRadius: 8,
                          spreadRadius: 0,
                        ),
                      ]
                    : null,
              ),
              child: DefaultTextStyle(
                style: TextStyle(
                  color: fgColor,
                  fontSize: widget.isLarge ? 18 : 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: widget.isLarge ? 1.0 : 0.5,
                ),
                child: IconTheme(
                  data: IconThemeData(color: fgColor),
                  child: widget.child,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
