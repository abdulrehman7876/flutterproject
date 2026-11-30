import 'package:flutter/material.dart';

/// SkillBridge Design System Colors
class AppColors {
  AppColors._();

  // Brand Primary & Secondary
  static const Color primary = Color(0xFF4338CA); // Deep Indigo
  static const Color primaryLight = Color(0xFF6366F1);
  static const Color primaryDark = Color(0xFF312E81);

  static const Color secondary = Color(0xFF38BDF8); // Sky Blue
  static const Color secondaryLight = Color(0xFF7DD3FC);
  static const Color secondaryDark = Color(0xFF0284C7);

  // Light Theme Surface & Backgrounds
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFE2E8F0);

  // Typography
  static const Color textPrimaryLight = Color(0xFF172033);
  static const Color textSecondaryLight = Color(0xFF64748B);
  static const Color textMutedLight = Color(0xFF94A3B8);

  // Status & Feedback Colors
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoLight = Color(0xFFDBEAFE);

  // Badge & Match Colors
  static const Color mutualMatch = Color(0xFF8B5CF6);
  static const Color mutualMatchBackground = Color(0xFFEDE9FE);
  static const Color partialMatch = Color(0xFF0284C7);
  static const Color partialMatchBackground = Color(0xFFE0F2FE);

  // Shimmer / Skeleton
  static const Color shimmerBase = Color(0xFFE2E8F0);
  static const Color shimmerHighlight = Color(0xFFF1F5F9);
}
