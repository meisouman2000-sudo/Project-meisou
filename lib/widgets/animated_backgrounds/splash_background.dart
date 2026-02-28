import 'dart:math';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// スプラッシュ用：浮遊オーブ＋流れるグラデーション
/// ADHD向け「おっ！」と引き込まれる高品質アニメーション
class SplashBackground extends StatefulWidget {
  const SplashBackground({super.key});

  @override
  State<SplashBackground> createState() => _SplashBackgroundState();
}

class _SplashBackgroundState extends State<SplashBackground>
    with TickerProviderStateMixin {
  late AnimationController _gradientController;
  late AnimationController _orbController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _gradientController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();

    _orbController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _gradientController.dispose();
    _orbController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_gradientController, _orbController, _pulseController]),
      builder: (context, _) {
        return CustomPaint(
          painter: _SplashBackgroundPainter(
            gradientT: _gradientController.value,
            orbT: _orbController.value,
            pulseT: _pulseController.value,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class _SplashBackgroundPainter extends CustomPainter {
  final double gradientT;
  final double orbT;
  final double pulseT;

  _SplashBackgroundPainter({
    required this.gradientT,
    required this.orbT,
    required this.pulseT,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. 流れるグラデーション背景
    final gradientRect = Rect.fromLTWH(0, 0, size.width * 1.5, size.height * 1.5);
    final gradientOffset = Offset(
      sin(gradientT * 2 * pi) * 50,
      cos(gradientT * 2 * pi) * 30,
    );
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        AppColors.background,
        Color.lerp(
          const Color(0xFF1A0A2E),
          const Color(0xFF0A1A2E),
          (sin(gradientT * 2 * pi) + 1) / 2,
        )!,
        Color.lerp(
          const Color(0xFF0D1525),
          const Color(0xFF15102A),
          (cos(gradientT * 2 * pi) + 1) / 2,
        )!,
        AppColors.background,
      ],
      stops: const [0.0, 0.3, 0.7, 1.0],
    );
    canvas.save();
    canvas.translate(gradientOffset.dx, gradientOffset.dy);
    canvas.drawRect(gradientRect, Paint()..shader = gradient.createShader(gradientRect));
    canvas.restore();

    // 2. 浮遊オーブ（クリスタル風・ゆっくり漂う）
    final orbPositions = [
      Offset(size.width * 0.2, size.height * 0.25),
      Offset(size.width * 0.8, size.height * 0.35),
      Offset(size.width * 0.5, size.height * 0.7),
      Offset(size.width * 0.1, size.height * 0.6),
      Offset(size.width * 0.9, size.height * 0.2),
      Offset(size.width * 0.6, size.height * 0.5),
    ];
    for (var i = 0; i < orbPositions.length; i++) {
      final phase = (orbT + i * 0.15) % 1.0;
      final x = orbPositions[i].dx + sin(phase * 2 * pi) * 35;
      final y = orbPositions[i].dy + cos(phase * 2 * pi * 0.7) * 28;
      final radius = 50.0 + sin(phase * 2 * pi + i) * 20;
      final alpha = 0.12 + sin(phase * 2 * pi) * 0.06;
      final color = i.isEven
          ? AppColors.primary.withValues(alpha: alpha)
          : AppColors.accent.withValues(alpha: alpha);
      canvas.drawCircle(
        Offset(x, y),
        radius,
        Paint()
          ..color = color
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
      );
    }

    // 3. 中央の柔らかいグロー（呼吸のように）
    final centerGlow = 80.0 + pulseT * 30;
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      centerGlow,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.12),
            AppColors.primary.withValues(alpha: 0.04),
            Colors.transparent,
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(Rect.fromCircle(center: Offset(size.width / 2, size.height / 2), radius: centerGlow)),
    );
  }

  @override
  bool shouldRepaint(covariant _SplashBackgroundPainter old) =>
      gradientT != old.gradientT || orbT != old.orbT || pulseT != old.pulseT;
}
