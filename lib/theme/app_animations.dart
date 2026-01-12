import 'package:flutter/material.dart';

/// Ghost Runner Animation Constants
/// 
/// Hierarchical animation system for consistent UX
class AppAnimations {
  AppAnimations._();

  // ═══════════════════════════════════════════════════════════════════
  // DURATIONS - Animation timing hierarchy
  // ═══════════════════════════════════════════════════════════════════
  
  /// Micro animations - Button press feedback, focus rings
  static const Duration micro = Duration(milliseconds: 100);
  
  /// Fast animations - Quick state changes
  static const Duration fast = Duration(milliseconds: 150);
  
  /// Standard animations - Page transitions, modal open
  static const Duration standard = Duration(milliseconds: 250);
  
  /// Emphasis animations - Record celebration, lap entry
  static const Duration emphasis = Duration(milliseconds: 350);
  
  /// Slow animations - Background effects, ambient pulse
  static const Duration slow = Duration(milliseconds: 500);
  
  /// Extended animations - Complex celebrations
  static const Duration extended = Duration(milliseconds: 800);

  // ═══════════════════════════════════════════════════════════════════
  // CURVES - Movement characteristics
  // ═══════════════════════════════════════════════════════════════════
  
  /// Default easing - Most UI transitions
  static const Curve defaultCurve = Curves.easeInOut;
  
  /// Quick out - Button releases, fast feedback
  static const Curve quickOut = Curves.easeOut;
  
  /// Bounce in - Celebratory entrances
  static const Curve bounceIn = Curves.elasticOut;
  
  /// Decelerate - Natural settling
  static const Curve decelerate = Curves.decelerate;
  
  /// Spring effect - Playful interactions
  static const Curve spring = Curves.easeOutBack;

  // ═══════════════════════════════════════════════════════════════════
  // SCALE VALUES - Transform magnitudes
  // ═══════════════════════════════════════════════════════════════════
  
  /// Button pressed state
  static const double buttonPressed = 0.95;
  
  /// Celebration pulse max
  static const double celebrationPulse = 1.05;
  
  /// Card hover lift
  static const double cardHover = 1.02;
}
