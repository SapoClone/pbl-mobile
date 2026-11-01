import 'package:flutter/material.dart';

/// Shared brand palette used throughout the application.
///
/// The emerald tones are intentionally separated from semantic success colors
/// so each surface can choose an appropriate level of emphasis.
abstract final class AppColors {
  static const Color brand = Color(0xFF008F6B);
  static const Color brandDark = Color(0xFF006B50);
  static const Color brandLight = Color(0xFFE7F5F0);
  static const Color brandSubtle = Color(0xFFF1FAF7);
  static const Color brandBorder = Color(0xFFCDEBE0);
}
