import 'package:flutter/material.dart';

/// Ghost Runner App Color Palette
/// 
/// Monochrome dark theme with cool gray (blue undertones)
/// Designed for precision timing focus and minimal cognitive load
class AppColors {
  AppColors._();

  // ═══════════════════════════════════════════════════════════════════
  // BACKGROUNDS - Cool gray spectrum with blue undertones
  // ═══════════════════════════════════════════════════════════════════
  
  /// Primary background - Near-black with subtle blue undertone
  /// HSL: 220°, 18%, 5%
  static const Color baseBackground = Color(0xFF0B0D10);
  
  /// Elevated surfaces - Cards, dialogs, modals
  /// HSL: 220°, 18%, 8%
  static const Color elevatedSurface = Color(0xFF12151A);
  
  /// Interactive surfaces - Buttons, input fields
  /// HSL: 220°, 18%, 12%
  static const Color interactiveSurface = Color(0xFF1A1E26);
  
  /// Borders and dividers - Subtle separation
  /// HSL: 220°, 15%, 18%
  static const Color border = Color(0xFF252A35);
  
  /// Hover/pressed state overlay
  static const Color hoverOverlay = Color(0xFF2A3040);

  // ═══════════════════════════════════════════════════════════════════
  // TEXT - High contrast for readability
  // ═══════════════════════════════════════════════════════════════════
  
  /// Primary text - Near-white with cool cast
  /// HSL: 220°, 12%, 92%
  static const Color textPrimary = Color(0xFFE8EAED);
  
  /// Secondary text - Labels, hints, subtitles
  /// HSL: 220°, 10%, 64%
  static const Color textSecondary = Color(0xFF9BA1AC);
  
  /// Tertiary text - Disabled states, timestamps
  /// HSL: 220°, 8%, 40%
  static const Color textTertiary = Color(0xFF5C6370);
  
  /// Monochrome accent - Focus rings, selections
  /// HSL: 220°, 6%, 46%
  static const Color accent = Color(0xFF6E7681);

  // ═══════════════════════════════════════════════════════════════════
  // SEMANTIC COLORS - State indicators
  // ═══════════════════════════════════════════════════════════════════
  
  /// Ahead of pace - Cyan-teal (not pure green)
  /// Visible on dark, less aggressive, colorblind-friendly
  /// HSL: 174°, 72%, 50%
  static const Color ahead = Color(0xFF2DD4BF);
  
  /// Behind pace - Orange (not pure red)
  /// Creates urgency without panic, high visibility
  /// HSL: 25°, 95%, 53%
  static const Color behind = Color(0xFFF97316);
  
  /// Record beaten celebration - Bright cyan
  /// HSL: 187°, 85%, 53%
  static const Color recordBeaten = Color(0xFF22D3EE);
  
  /// Failed attempt indicator - Rose (soft failure)
  /// HSL: 347°, 96%, 72%
  static const Color failedAttempt = Color(0xFFFB7185);
  
  /// Personal best highlight - Gold
  /// HSL: 45°, 96%, 56%
  static const Color personalBest = Color(0xFFFBBF24);

  // ═══════════════════════════════════════════════════════════════════
  // GLOW EFFECTS - For indicator emphasis
  // ═══════════════════════════════════════════════════════════════════
  
  static Color aheadGlow = ahead.withValues(alpha: 0.3);
  static Color behindGlow = behind.withValues(alpha: 0.3);
  static Color recordGlow = recordBeaten.withValues(alpha: 0.4);
}
