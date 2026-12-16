import 'package:flutter/material.dart';

/// AppColors holds all brand palette colors for WARDI.
///
/// Palette requested:
/// - Background: #F8F5F0
/// - Secondary:  #E8D9CE
/// - Primary:    #C99F91
/// - Brown:      #55443E
/// - Dark Text:  #292725
/// - White:      #FFFFFF
/// - Border:     #EAE3DC
class AppColors {
  AppColors._();

  // Core Brand Colors
  static const Color background = Color(0xFFF8F5F0);
  static const Color secondary = Color(0xFFE8D9CE);
  static const Color primary = Color(0xFFC99F91);
  static const Color brown = Color(0xFF55443E);
  static const Color darkText = Color(0xFF292725);
  static const Color white = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFEAE3DC);

  // Harmonious Tints and Accents
  static const Color primaryLight = Color(0xFFE5C8BF);
  static const Color primaryDark = Color(0xFFA57769);
  static const Color secondaryLight = Color(0xFFF4ECE5);
  static const Color mutedText = Color(0xFF786F6B);
  static const Color lightText = Color(0xFFAAA19B);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color surfaceOverlay = Color(0x0C292725);

  // Feedback Colors (tuned to brand warmth)
  static const Color success = Color(0xFF5A8E65);
  static const Color error = Color(0xFFC95B5B);
  static const Color warning = Color(0xFFD49A3E);
  static const Color info = Color(0xFF6B8BA4);

  // Shadows
  static const Color shadow = Color(0x0F55443E);
}
