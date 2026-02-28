import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Mind Buddy デザインシステム
/// README2.md トレンド準拠: ダーク/ライト・ソフト角丸・太めタイポグラフィ・アクセシビリティ

/// 角丸の統一（ソフトな角丸でやさしい印象）
class AppRadius {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double full = 999;
}

/// タップターゲット最小サイズ（アクセシビリティ・HIG）
const double kMinTouchTarget = 48.0;

class AppColors {
  // ダーク用
  static const Color background = Color(0xFF0D0D1A);
  static const Color surface = Color(0xFF1A1A2E);
  static const Color surfaceLight = Color(0xFF252542);
  static const Color cardBackground = Color(0xFF16213E);

  // ライト用
  static const Color backgroundLight = Color(0xFFF8F9FE);
  static const Color surfaceLightBg = Color(0xFFFFFFFF);
  static const Color surfaceLightElevated = Color(0xFFF0F2FF);
  static const Color cardBackgroundLight = Color(0xFFFFFFFF);

  // アクセント（共通）
  static const Color primary = Color(0xFF7C5CFC);
  static const Color primaryLight = Color(0xFFA78BFA);
  static const Color secondary = Color(0xFF06D6A0);
  static const Color accent = Color(0xFF00D4FF);
  static const Color gold = Color(0xFFFFD700);
  static const Color emergency = Color(0xFFFF6B6B);

  // テキスト（ダーク）
  static const Color textPrimary = Color(0xFFF0F0FF);
  static const Color textSecondary = Color(0xFF9898B8);
  static const Color textMuted = Color(0xFF5C5C7E);

  // テキスト（ライト）
  static const Color textPrimaryLight = Color(0xFF1A1A2E);
  static const Color textSecondaryLight = Color(0xFF5C5C7E);
  static const Color textMutedLight = Color(0xFF9898B8);

  // 状態
  static const Color locked = Color(0xFF3A3A5C);
  static const Color active = Color(0xFF7C5CFC);
  static const Color completed = Color(0xFFFFD700);

  // グラデーション
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF7C5CFC), Color(0xFF00D4FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient crystalGradient = LinearGradient(
    colors: [Color(0xFF06D6A0), Color(0xFF00D4FF), Color(0xFF7C5CFC)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient emergencyGradient = LinearGradient(
    colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const RadialGradient glowGradient = RadialGradient(
    colors: [Color(0x407C5CFC), Color(0x007C5CFC)],
    radius: 0.8,
  );
}

class AppTheme {
  /// ダークテーマ（Deference: コンテンツ優先・控えめなUI）
  static ThemeData get darkTheme {
    final base = ThemeData(brightness: Brightness.dark);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.primary,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        onSurfaceVariant: AppColors.textSecondary,
        error: AppColors.emergency,
      ),
      textTheme: _buildTextTheme(AppColors.textPrimary, AppColors.textSecondary, AppColors.textMuted),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          minimumSize: const Size(kMinTouchTarget, kMinTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(kMinTouchTarget, kMinTouchTarget),
        ),
      ),
    );
  }

  /// ライトテーマ（アダプティブテーマ用）
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.backgroundLight,
      primaryColor: AppColors.primary,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surfaceLightBg,
        onSurface: AppColors.textPrimaryLight,
        onSurfaceVariant: AppColors.textSecondaryLight,
        error: AppColors.emergency,
      ),
      textTheme: _buildTextTheme(
        AppColors.textPrimaryLight,
        AppColors.textSecondaryLight,
        AppColors.textMutedLight,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surfaceLightBg,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMutedLight,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardBackgroundLight,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(kMinTouchTarget, kMinTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(kMinTouchTarget, kMinTouchTarget),
        ),
      ),
    );
  }

  /// 太め・読みやすいタイポグラフィ（Clarity）
  static TextTheme _buildTextTheme(Color primary, Color secondary, Color muted) {
    return GoogleFonts.notoSansJpTextTheme(
      TextTheme(
        displayLarge: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w700,
          color: primary,
          letterSpacing: -0.5,
        ),
        displayMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: primary,
        ),
        titleLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: primary,
        ),
        titleMedium: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: primary,
        ),
        bodyLarge: TextStyle(fontSize: 17, color: primary),
        bodyMedium: TextStyle(fontSize: 15, color: secondary),
        bodySmall: TextStyle(fontSize: 13, color: muted),
        labelLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: primary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
