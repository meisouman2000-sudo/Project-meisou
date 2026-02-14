import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/app_icons.dart';
import '../models/user_type.dart';

/// マインド・レシーバー（静寂の器） - 経験値の可視化
/// レベルで器の形状が進化、液体の色が継続日数で変化
/// 波紋エフェクトでレップ数を表現
class CrystalGauge extends StatefulWidget {
  final double progress;     // 0.0 ~ 1.0
  final int currentExp;
  final int maxExp;
  final int level;
  final int vesselShape;     // 1:球体, 2:星型, 3:ハスの花
  final double liquidClarity; // 0.0:濁り ~ 1.0:澄み切った青
  final UserType userType;
  final int reps;            // 今回のレップ数（波紋表現用）

  const CrystalGauge({
    super.key,
    this.progress = 0.65,
    this.currentExp = 650,
    this.maxExp = 1000,
    this.level = 5,
    this.vesselShape = 1,
    this.liquidClarity = 0.5,
    this.userType = UserType.diver,
    this.reps = 0,
  });

  @override
  State<CrystalGauge> createState() => _CrystalGaugeState();
}

class _CrystalGaugeState extends State<CrystalGauge>
    with TickerProviderStateMixin {
  late AnimationController _glowController;
  late AnimationController _rippleController;
  late AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _rippleController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    _floatController = AnimationController(
      duration: const Duration(milliseconds: 4000),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowController.dispose();
    _rippleController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  /// タイプ別の基本カラー
  Color get _baseColor => widget.userType == UserType.diver
      ? const Color(0xFF6EC1E4) // 淡い青
      : const Color(0xFFE4A06E); // 淡いオレンジ

  /// タイプ別のアクセントカラー
  Color get _accentColor => widget.userType == UserType.diver
      ? const Color(0xFF00D4FF)
      : const Color(0xFFFF8C00);

  /// 器の形のアイコン
  IconData get _vesselIcon {
    switch (widget.vesselShape) {
      case 1: return AppIcons.vesselSphere;   // 球体
      case 2: return AppIcons.vesselStar;     // 星型
      case 3: return AppIcons.vesselLotus;    // ハスの花
      default: return AppIcons.vesselSphere;
    }
  }

  /// 器の名前
  String get _vesselName {
    switch (widget.vesselShape) {
      case 1: return '初心の器';
      case 2: return '結晶の器';
      case 3: return '覚醒の器';
      default: return '初心の器';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_glowController, _rippleController, _floatController]),
      builder: (context, child) {
        final glowIntensity = 0.3 + (_glowController.value * 0.4);
        final floatOffset = sin(_floatController.value * pi) * 4;

        return Transform.translate(
          offset: Offset(0, floatOffset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 器の名前
              Text(
                _vesselName,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _accentColor.withValues(alpha: 0.8),
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),

              // メインの器
              Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _accentColor.withValues(alpha: glowIntensity * 0.5),
                      blurRadius: 40,
                      spreadRadius: 8,
                    ),
                    BoxShadow(
                      color: _baseColor.withValues(alpha: glowIntensity * 0.3),
                      blurRadius: 60,
                      spreadRadius: 12,
                    ),
                  ],
                ),
                child: CustomPaint(
                  painter: _ReceiverPainter(
                    progress: widget.progress,
                    glowIntensity: glowIntensity,
                    ripplePhase: _rippleController.value,
                    baseColor: _baseColor,
                    accentColor: _accentColor,
                    liquidClarity: widget.liquidClarity,
                    vesselShape: widget.vesselShape,
                    reps: widget.reps,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 器のアイコン
                        Icon(
                          _vesselIcon,
                          size: 28,
                          color: _accentColor,
                        ),
                        const SizedBox(height: 2),
                        // レベル
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                          decoration: BoxDecoration(
                            color: _accentColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Lv.${widget.level}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: _accentColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        // EXP
                        Text(
                          '${widget.currentExp}',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: _accentColor,
                          ),
                        ),
                        Text(
                          '/ ${widget.maxExp} EXP',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// マインド・レシーバーの描画
class _ReceiverPainter extends CustomPainter {
  final double progress;
  final double glowIntensity;
  final double ripplePhase;
  final Color baseColor;
  final Color accentColor;
  final double liquidClarity;
  final int vesselShape;
  final int reps;

  _ReceiverPainter({
    required this.progress,
    required this.glowIntensity,
    required this.ripplePhase,
    required this.baseColor,
    required this.accentColor,
    required this.liquidClarity,
    required this.vesselShape,
    required this.reps,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;
    const strokeWidth = 4.0;

    // 背景の円
    final bgPaint = Paint()
      ..color = AppColors.surfaceLight.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, bgPaint);

    // 液体の色（澄み度で変化）
    final liquidColor = Color.lerp(
      baseColor.withValues(alpha: 0.2),
      accentColor.withValues(alpha: 0.15),
      liquidClarity,
    )!;

    // 内側の液体表現（下から溜まる）
    final liquidHeight = radius * 2 * progress;
    final liquidTop = center.dy + radius - liquidHeight;
    final liquidPaint = Paint()
      ..color = liquidColor
      ..style = PaintingStyle.fill;

    canvas.save();
    final clipPath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius - strokeWidth));
    canvas.clipPath(clipPath);

    // 液体本体
    final liquidRect = Rect.fromLTRB(
      center.dx - radius,
      liquidTop,
      center.dx + radius,
      center.dy + radius,
    );
    canvas.drawRect(liquidRect, liquidPaint);

    // 波紋エフェクト（レップ数に応じた光の粒）
    final random = Random(42);
    final particleCount = (reps * 0.5).clamp(0, 15).toInt();
    for (int i = 0; i < particleCount; i++) {
      final angle = ripplePhase * 2 * pi + (i * 2 * pi / particleCount);
      final particleRadius = radius * 0.3 * (0.5 + random.nextDouble() * 0.5);
      final px = center.dx + cos(angle) * particleRadius;
      final py = liquidTop + (center.dy + radius - liquidTop) * (0.2 + random.nextDouble() * 0.6);

      final particlePaint = Paint()
        ..color = accentColor.withValues(alpha: 0.3 + glowIntensity * 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

      final particleSize = 2.0 + random.nextDouble() * 3.0;
      canvas.drawCircle(Offset(px, py), particleSize, particlePaint);
    }

    // 液面の波打ち
    if (progress > 0.05) {
      final wavePaint = Paint()
        ..color = accentColor.withValues(alpha: 0.2)
        ..style = PaintingStyle.fill;
      final wavePath = Path();
      wavePath.moveTo(center.dx - radius, liquidTop);
      for (double x = -radius; x <= radius; x += 2) {
        final wave = sin((x / radius * 2 * pi) + ripplePhase * 2 * pi) * 3;
        wavePath.lineTo(center.dx + x, liquidTop + wave);
      }
      wavePath.lineTo(center.dx + radius, liquidTop + 8);
      wavePath.lineTo(center.dx - radius, liquidTop + 8);
      wavePath.close();
      canvas.drawPath(wavePath, wavePaint);
    }

    canvas.restore();

    // 外側の進捗リング（グラデーション）
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: -pi / 2,
        endAngle: 3 * pi / 2,
        colors: [
          baseColor,
          accentColor,
          baseColor.withValues(alpha: 0.5),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    final progressAngle = 2 * pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      progressAngle,
      false,
      ringPaint,
    );

    // 先端グロー
    final tipAngle = -pi / 2 + progressAngle;
    final tipX = center.dx + radius * cos(tipAngle);
    final tipY = center.dy + radius * sin(tipAngle);
    final tipPaint = Paint()
      ..color = accentColor.withValues(alpha: glowIntensity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(Offset(tipX, tipY), 6, tipPaint);

    // 器の形状に応じた装飾
    if (vesselShape >= 2) {
      // 星型以上は外側に光の点
      for (int i = 0; i < 6; i++) {
        final starAngle = (i * pi / 3) + ripplePhase * pi;
        final starDist = radius + 6;
        final sx = center.dx + cos(starAngle) * starDist;
        final sy = center.dy + sin(starAngle) * starDist;
        final starPaint = Paint()
          ..color = accentColor.withValues(alpha: 0.2 + glowIntensity * 0.2)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
        canvas.drawCircle(Offset(sx, sy), 2.5, starPaint);
      }
    }
    if (vesselShape >= 3) {
      // ハスの花は二重リング
      final outerRingPaint = Paint()
        ..color = accentColor.withValues(alpha: 0.1 + glowIntensity * 0.1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawCircle(center, radius + 12, outerRingPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ReceiverPainter oldDelegate) => true;
}
