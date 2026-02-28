import 'dart:math';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// オンボーディング画面用：ページごとに異なる背景アニメーション
/// 0: 紫・シアン（ウェルカム）
/// 1: シアン・青（診断・分析）
/// 2: エメラルド・ゴールド（成長・バディ）
class OnboardingPageBackground extends StatefulWidget {
  final int pageIndex;

  const OnboardingPageBackground({super.key, required this.pageIndex});

  @override
  State<OnboardingPageBackground> createState() => _OnboardingPageBackgroundState();
}

class _OnboardingPageBackgroundState extends State<OnboardingPageBackground>
    with TickerProviderStateMixin {
  late AnimationController _gradientController;
  late AnimationController _particleController;
  @override
  void initState() {
    super.initState();
    _gradientController = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    )..repeat();

    _particleController = AnimationController(
      duration: const Duration(seconds: 6),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _gradientController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_gradientController, _particleController]),
      builder: (context, _) {
        return CustomPaint(
          painter: _OnboardingBackgroundPainter(
            pageIndex: widget.pageIndex,
            gradientT: _gradientController.value,
            particleT: _particleController.value,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class _OnboardingBackgroundPainter extends CustomPainter {
  final int pageIndex;
  final double gradientT;
  final double particleT;

  _OnboardingBackgroundPainter({
    required this.pageIndex,
    required this.gradientT,
    required this.particleT,
  });

  List<Color> _getPageColors() {
    switch (pageIndex) {
      case 0:
        return [
          AppColors.primary,
          AppColors.accent,
          const Color(0xFF1A1A2E),
        ];
      case 1:
        return [
          AppColors.accent,
          const Color(0xFF1A3A4A),
          const Color(0xFF0D1525),
        ];
      case 2:
        return [
          AppColors.secondary,
          AppColors.gold,
          const Color(0xFF0A1A15),
        ];
      default:
        return [AppColors.primary, AppColors.accent, AppColors.background];
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final colors = _getPageColors();

    // 1. 流れるグラデーション
    final t = gradientT * 2 * pi;
    final gradient = LinearGradient(
      begin: Alignment(-0.5 + sin(t) * 0.3, -0.5 + cos(t) * 0.3),
      end: Alignment(0.5 - sin(t) * 0.3, 0.5 - cos(t) * 0.3),
      colors: [
        colors[0].withValues(alpha: 0.15),
        colors[1].withValues(alpha: 0.08),
        colors[2],
        colors[0].withValues(alpha: 0.05),
      ],
      stops: const [0.0, 0.3, 0.6, 1.0],
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..shader = gradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    // 2. ページ別の浮遊パーティクル
    final particleCount = pageIndex == 0 ? 8 : pageIndex == 1 ? 12 : 6;
    for (var i = 0; i < particleCount; i++) {
      final phase = (particleT + i / particleCount) % 1.0;
      final x = (size.width * (0.1 + i * 0.12)) + sin(phase * 2 * pi + i) * 40;
      final y = (size.height * (0.2 + (i % 3) * 0.25)) + cos(phase * 2 * pi * 0.8) * 30;
      final radius = 20.0 + sin(phase * 2 * pi) * 10;
      final alpha = 0.06 + sin(phase * 2 * pi + i * 0.5) * 0.04;
      final color = i.isEven ? colors[0].withValues(alpha: alpha) : colors[1].withValues(alpha: alpha);
      canvas.drawCircle(
        Offset(x, y),
        radius,
        Paint()
          ..color = color
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 25),
      );
    }

    // 3. ページ別のアクセントグロー
    final glowX = size.width * (0.5 + sin(gradientT * 2 * pi) * 0.2);
    final glowY = size.height * (0.4 + cos(gradientT * 2 * pi * 0.7) * 0.15);
    canvas.drawCircle(
      Offset(glowX, glowY),
      120,
      Paint()
        ..shader = RadialGradient(
          colors: [
            colors[0].withValues(alpha: 0.12),
            colors[0].withValues(alpha: 0.04),
            Colors.transparent,
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(Rect.fromCircle(center: Offset(glowX, glowY), radius: 120)),
    );
  }

  @override
  bool shouldRepaint(covariant _OnboardingBackgroundPainter old) =>
      pageIndex != old.pageIndex || gradientT != old.gradientT || particleT != old.particleT;
}
