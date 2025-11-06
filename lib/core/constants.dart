import 'package:flutter/material.dart';

/// A palette of colours used throughout the application.
///
/// You can adjust these values to match your brand.  When tweaking colours,
/// ensure sufficient contrast for readability; slight adjustments are fine
/// as long as the overall vibe stays consistent.
class AppColors {
  static const primary = Color(0xFF6C4EFF);
  static const secondary = Color(0xFFFF8FAB);
  static const accent = Color(0xFF00C2A8);
  static const background = Color(0xFFFFF8FB);
  static const surface = Color(0xFFFFFFFF);
  static const error = Color(0xFFE85D75);
  static const textPrimary = Color(0xFF121212);
  static const textSecondary = Color(0xFF4A4A4A);

  /// Category specific colours used in chips and charts.
  static const Map<String, Color> categoryColors = {
    'Food': Color(0xFFFFC107),
    'Travel': Color(0xFF2196F3),
    'Shopping': Color(0xFF9C27B0),
    'Bills': Color(0xFFFF5722),
    'Other': Color(0xFF4CAF50),
  };
}

/// A list of available spending categories.
const List<String> kCategories = ['Food', 'Travel', 'Shopping', 'Bills', 'Other'];