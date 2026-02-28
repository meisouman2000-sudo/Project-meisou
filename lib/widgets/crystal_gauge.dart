import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/user_type.dart';

/// クリスタル・ゲージ — クリスタルの入れ物に水が溜まっていくイメージ
/// レベルで器のカット面が進化、液体の色が継続日数で変化
/// 泡パーティクルとプリズム反射で幻想的な表現
class CrystalGauge extends StatefulWidget {
  final double progress;     // 0.0 ~ 1.0
  final int currentExp;
  final int maxExp;
  final int level;
  final int vesselShape;     // 1:シンプル, 2:ファセット, 3:マスター
  final double liquidClarity; // 0.0:濁り ~ 1.0:澄み切った水色
  final UserType userType;
  final int reps;            // 今回のレップ数（泡表現用）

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
  late AnimationController _waveController;
  late AnimationController _floatController;
  late AnimationController _bubbleController;

  @override
  void initState() {
    super.initState();
    // クリスタルの呼吸グロー
    _glowController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    // 水面の波アニメーション
    _waveController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();

    // 全体の浮遊感
    _floatController = AnimationController(
      duration: const Duration(milliseconds: 5000),
      vsync: this,
    )..repeat(reverse: true);

    // 泡の上昇アニメーション
    _bubbleController = AnimationController(
      duration: const Duration(seconds: 6),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _glowController.dispose();
    _waveController.dispose();
    _floatController.dispose();
    _bubbleController.dispose();
    super.dispose();
  }

  /// タイプ別のベースカラー（水の色）
  Color get _baseColor => widget.userType == UserType.diver
      ? const Color(0xFF6EC1E4) // 淡い水色
      : const Color(0xFFE4A06E); // 淡いオレンジ

  /// タイプ別のアクセントカラー
  Color get _accentColor => widget.userType == UserType.diver
      ? const Color(0xFF00D4FF)
      : const Color(0xFFFF8C00);

  /// クリスタルのカラー
  Color get _crystalBase => widget.userType == UserType.diver
      ? const Color(0xFFB8E6F8) // 淡い水晶ブルー
      : const Color(0xFFF8D8B8); // 淡い水晶オレンジ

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
      animation: Listenable.merge([
        _glowController, _waveController, _floatController, _bubbleController,
      ]),
      builder: (context, child) {
        final glowIntensity = 0.3 + (_glowController.value * 0.4);
        final floatOffset = sin(_floatController.value * pi) * 3;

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

              // メインのクリスタル容器
              SizedBox(
                width: 190,
                height: 220,
                child: CustomPaint(
                  painter: _CrystalVesselPainter(
                    progress: widget.progress,
                    glowIntensity: glowIntensity,
                    wavePhase: _waveController.value,
                    bubblePhase: _bubbleController.value,
                    baseColor: _baseColor,
                    accentColor: _accentColor,
                    crystalBase: _crystalBase,
                    liquidClarity: widget.liquidClarity,
                    vesselShape: widget.vesselShape,
                    reps: widget.reps,
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // レベル
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _accentColor.withValues(alpha: 0.3),
                                width: 1,
                              ),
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
                          // EXP数値
                          Text(
                            '${widget.currentExp}',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white.withValues(alpha: 0.95),
                              shadows: [
                                Shadow(
                                  color: _accentColor.withValues(alpha: 0.6),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '/ ${widget.maxExp} EXP',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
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

/// クリスタル容器の描画 — 宝石型の器に水が溜まるビジュアル
class _CrystalVesselPainter extends CustomPainter {
  final double progress;
  final double glowIntensity;
  final double wavePhase;
  final double bubblePhase;
  final Color baseColor;
  final Color accentColor;
  final Color crystalBase;
  final double liquidClarity;
  final int vesselShape;
  final int reps;

  _CrystalVesselPainter({
    required this.progress,
    required this.glowIntensity,
    required this.wavePhase,
    required this.bubblePhase,
    required this.baseColor,
    required this.accentColor,
    required this.crystalBase,
    required this.liquidClarity,
    required this.vesselShape,
    required this.reps,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // クリスタル容器のパスを構築
    final vesselPath = _buildVesselPath(size);

    // 1. 外側のグロー（神秘的な発光）
    _drawOuterGlow(canvas, cx, cy, size);

    // 2. クリスタル容器の背景（半透明ガラス質感）
    _drawCrystalBody(canvas, vesselPath, size);

    // 3. 液体（水が溜まる表現）
    _drawLiquid(canvas, vesselPath, size);

    // 4. 泡パーティクル
    _drawBubbles(canvas, vesselPath, size);

    // 5. ファセットハイライト（反射光）
    _drawFacetHighlights(canvas, size);

    // 6. プリズム効果（虹色のカラーシフト）
    _drawPrismEffect(canvas, vesselPath, size);

    // 7. 容器の輪郭（キラリとした縁取り）
    _drawVesselOutline(canvas, vesselPath, size);

    // 8. 上部の装飾（容器の蓋 / 口部分）
    _drawTopDecoration(canvas, size);
  }

  /// クリスタル容器のパスを構築 — レベルに応じて形状が変化
  Path _buildVesselPath(Size size) {
    final cx = size.width / 2;
    final path = Path();

    // 全レベル共通: 上が広く下がすぼまるクリスタル瓶の形状
    final topY = size.height * 0.14;      // 容器上部
    final bottomY = size.height * 0.88;   // 容器下部
    final neckY = size.height * 0.10;     // 口の位置
    final shoulderY = size.height * 0.20; // 肩の位置

    final neckWidth = size.width * 0.18;  // 口の幅
    final bodyWidth = size.width * 0.42;  // 胴体の幅

    if (vesselShape >= 3) {
      // 覚醒の器: 八角形のファセットカット（より豪華）
      final midY = (topY + bottomY) / 2;
      final bottomMidY = (midY + bottomY) / 2;
      final topMidY = (topY + midY) / 2;

      path.moveTo(cx - neckWidth, neckY);
      path.lineTo(cx + neckWidth, neckY);
      path.lineTo(cx + neckWidth * 1.2, shoulderY);
      path.lineTo(cx + bodyWidth, topMidY);
      path.lineTo(cx + bodyWidth * 1.05, midY);
      path.lineTo(cx + bodyWidth * 0.95, bottomMidY);
      path.lineTo(cx + bodyWidth * 0.4, bottomY);
      path.lineTo(cx, bottomY + 8);
      path.lineTo(cx - bodyWidth * 0.4, bottomY);
      path.lineTo(cx - bodyWidth * 0.95, bottomMidY);
      path.lineTo(cx - bodyWidth * 1.05, midY);
      path.lineTo(cx - bodyWidth, topMidY);
      path.lineTo(cx - neckWidth * 1.2, shoulderY);
      path.lineTo(cx - neckWidth, neckY);
      path.close();
    } else if (vesselShape >= 2) {
      // 結晶の器: 六角形のファセットカット
      final midY = (shoulderY + bottomY) / 2;

      path.moveTo(cx - neckWidth, neckY);
      path.lineTo(cx + neckWidth, neckY);
      path.lineTo(cx + neckWidth * 1.1, shoulderY);
      path.lineTo(cx + bodyWidth, midY);
      path.lineTo(cx + bodyWidth * 0.5, bottomY);
      path.lineTo(cx, bottomY + 6);
      path.lineTo(cx - bodyWidth * 0.5, bottomY);
      path.lineTo(cx - bodyWidth, midY);
      path.lineTo(cx - neckWidth * 1.1, shoulderY);
      path.lineTo(cx - neckWidth, neckY);
      path.close();
    } else {
      // 初心の器: シンプルなダイヤモンド型
      final midY = (shoulderY + bottomY) * 0.45;

      path.moveTo(cx - neckWidth, neckY);
      path.lineTo(cx + neckWidth, neckY);
      path.lineTo(cx + neckWidth, shoulderY);
      path.lineTo(cx + bodyWidth * 0.9, midY);
      path.lineTo(cx + bodyWidth * 0.3, bottomY);
      path.lineTo(cx, bottomY + 4);
      path.lineTo(cx - bodyWidth * 0.3, bottomY);
      path.lineTo(cx - bodyWidth * 0.9, midY);
      path.lineTo(cx - neckWidth, shoulderY);
      path.lineTo(cx - neckWidth, neckY);
      path.close();
    }

    return path;
  }

  /// 外側のグロー
  void _drawOuterGlow(Canvas canvas, double cx, double cy, Size size) {
    // メインのグロー
    final glowPaint = Paint()
      ..color = accentColor.withValues(alpha: glowIntensity * 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy), width: size.width * 0.9, height: size.height * 0.7),
      glowPaint,
    );

    // セカンダリグロー（色をずらして深み）
    final glow2 = Paint()
      ..color = baseColor.withValues(alpha: glowIntensity * 0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + 10), width: size.width * 1.1, height: size.height * 0.85),
      glow2,
    );
  }

  /// クリスタル容器の本体
  void _drawCrystalBody(Canvas canvas, Path vesselPath, Size size) {
    final cx = size.width / 2;
    final top = size.height * 0.10;
    final bottom = size.height * 0.90;

    // ガラス質感のグラデーション塗り
    final bodyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          crystalBase.withValues(alpha: 0.12),
          crystalBase.withValues(alpha: 0.08),
          crystalBase.withValues(alpha: 0.15),
          crystalBase.withValues(alpha: 0.10),
        ],
        stops: const [0.0, 0.3, 0.7, 1.0],
      ).createShader(Rect.fromLTRB(0, top, size.width, bottom));
    canvas.drawPath(vesselPath, bodyPaint);

    // 内側の微妙な輝き
    final innerGlow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.2),
        radius: 0.9,
        colors: [
          Colors.white.withValues(alpha: 0.08),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromCenter(center: Offset(cx, size.height * 0.4), width: size.width * 0.7, height: size.height * 0.6),
      );
    canvas.drawPath(vesselPath, innerGlow);
  }

  /// 液体の描画（水が溜まる表現）
  void _drawLiquid(Canvas canvas, Path vesselPath, Size size) {
    if (progress <= 0.01) return;

    final cx = size.width / 2;
    final topY = size.height * 0.14;
    final bottomY = size.height * 0.90;
    final totalHeight = bottomY - topY;

    // 液面の位置
    final liquidHeight = totalHeight * progress;
    final liquidTop = bottomY - liquidHeight;

    // 液体の色（澄み度で変化）
    final waterColorBase = Color.lerp(
      baseColor.withValues(alpha: 0.25),
      accentColor.withValues(alpha: 0.35),
      liquidClarity,
    )!;

    final waterColorDeep = Color.lerp(
      baseColor.withValues(alpha: 0.4),
      accentColor.withValues(alpha: 0.55),
      liquidClarity,
    )!;

    canvas.save();
    canvas.clipPath(vesselPath);

    // 液体本体（グラデーション）
    final liquidPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          waterColorBase,
          waterColorDeep,
          waterColorDeep.withValues(alpha: waterColorDeep.a * 1.2),
        ],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(Rect.fromLTRB(0, liquidTop, size.width, bottomY));

    final liquidRect = Rect.fromLTRB(0, liquidTop, size.width, bottomY + 10);
    canvas.drawRect(liquidRect, liquidPaint);

    // 液面の波打ち（2重の波）
    if (progress > 0.05) {
      // 第1の波
      final wave1Paint = Paint()
        ..color = accentColor.withValues(alpha: 0.15 + glowIntensity * 0.1)
        ..style = PaintingStyle.fill;
      final wave1Path = Path();
      wave1Path.moveTo(0, liquidTop);
      for (double x = 0; x <= size.width; x += 1.5) {
        final wave = sin((x / size.width * 3 * pi) + wavePhase * 2 * pi) * 3.5;
        final wave2 = sin((x / size.width * 5 * pi) + wavePhase * 2 * pi * 1.3) * 1.5;
        wave1Path.lineTo(x, liquidTop + wave + wave2);
      }
      wave1Path.lineTo(size.width, liquidTop + 12);
      wave1Path.lineTo(0, liquidTop + 12);
      wave1Path.close();
      canvas.drawPath(wave1Path, wave1Paint);

      // 液面のハイライトライン（光の反射）
      final hlPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.2 + glowIntensity * 0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;
      final hlPath = Path();
      hlPath.moveTo(cx - size.width * 0.3, liquidTop);
      for (double x = cx - size.width * 0.3; x <= cx + size.width * 0.3; x += 1) {
        final wave = sin((x / size.width * 3 * pi) + wavePhase * 2 * pi) * 2.5;
        hlPath.lineTo(x, liquidTop + wave - 0.5);
      }
      canvas.drawPath(hlPath, hlPaint);
    }

    // 水中の光の筋（コースティクス風）
    if (progress > 0.15) {
      final random = Random(77);
      final causticCount = 3 + (vesselShape - 1) * 2;
      for (int i = 0; i < causticCount; i++) {
        final startX = cx + (random.nextDouble() - 0.5) * size.width * 0.5;
        final startY = liquidTop + totalHeight * 0.1;
        final endX = startX + (random.nextDouble() - 0.5) * 30;
        final endY = liquidTop + liquidHeight * (0.4 + random.nextDouble() * 0.5);

        final causticPaint = Paint()
          ..color = Colors.white.withValues(alpha: 0.06 + glowIntensity * 0.04)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0 + random.nextDouble() * 1.5
          ..strokeCap = StrokeCap.round;

        final path = Path()
          ..moveTo(startX, startY)
          ..quadraticBezierTo(
            (startX + endX) / 2 + sin(wavePhase * 2 * pi + i) * 8,
            (startY + endY) / 2,
            endX,
            endY,
          );
        canvas.drawPath(path, causticPaint);
      }
    }

    canvas.restore();
  }

  /// 泡パーティクル（水中を上昇する泡）
  void _drawBubbles(Canvas canvas, Path vesselPath, Size size) {
    if (progress <= 0.1) return;

    final cx = size.width / 2;
    final topY = size.height * 0.14;
    final bottomY = size.height * 0.90;
    final totalHeight = bottomY - topY;
    final liquidHeight = totalHeight * progress;
    final liquidTop = bottomY - liquidHeight;

    canvas.save();
    canvas.clipPath(vesselPath);

    final random = Random(42);
    final bubbleCount = 6 + (reps * 0.3).clamp(0, 10).toInt();

    for (int i = 0; i < bubbleCount; i++) {
      // 泡の位置（bubblePhaseで上昇アニメーション）
      final phaseOffset = (i / bubbleCount + bubblePhase) % 1.0;
      final bx = cx + (random.nextDouble() - 0.5) * size.width * 0.35;
      final by = bottomY - phaseOffset * liquidHeight;

      // 液面より上にある泡は描画しない
      if (by < liquidTop + 3) continue;

      final bubbleSize = 1.5 + random.nextDouble() * 3.5;
      final bubbleAlpha = (0.2 + random.nextDouble() * 0.3) * (1.0 - phaseOffset * 0.5);

      // 泡の本体
      final bubblePaint = Paint()
        ..color = Colors.white.withValues(alpha: bubbleAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8;
      canvas.drawCircle(Offset(bx, by), bubbleSize, bubblePaint);

      // 泡のハイライト
      final hlPaint = Paint()
        ..color = Colors.white.withValues(alpha: bubbleAlpha * 0.8);
      canvas.drawCircle(
        Offset(bx - bubbleSize * 0.25, by - bubbleSize * 0.25),
        bubbleSize * 0.25,
        hlPaint,
      );
    }

    canvas.restore();
  }

  /// ファセットハイライト（クリスタルの面ごとの反射光）
  void _drawFacetHighlights(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final topY = size.height * 0.14;
    final bottomY = size.height * 0.88;

    // 左上のメインハイライト
    final hl1 = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.25 * glowIntensity),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTRB(
        cx - size.width * 0.4, topY,
        cx - size.width * 0.05, size.height * 0.45,
      ));

    final hl1Path = Path()
      ..moveTo(cx - size.width * 0.08, topY + 20)
      ..lineTo(cx - size.width * 0.38, size.height * 0.35)
      ..lineTo(cx - size.width * 0.08, size.height * 0.45)
      ..close();
    canvas.drawPath(hl1Path, hl1);

    // 右のサブハイライト
    if (vesselShape >= 2) {
      final hl2 = Paint()
        ..color = Colors.white.withValues(alpha: 0.12 * glowIntensity);
      final hl2Path = Path()
        ..moveTo(cx + size.width * 0.1, size.height * 0.30)
        ..lineTo(cx + size.width * 0.38, size.height * 0.45)
        ..lineTo(cx + size.width * 0.15, size.height * 0.55)
        ..close();
      canvas.drawPath(hl2Path, hl2);
    }

    // レベル3: 下部の反射光
    if (vesselShape >= 3) {
      final hl3 = Paint()
        ..color = Colors.white.withValues(alpha: 0.08 * glowIntensity);
      final hl3Path = Path()
        ..moveTo(cx - size.width * 0.25, size.height * 0.65)
        ..lineTo(cx, bottomY)
        ..lineTo(cx + size.width * 0.1, size.height * 0.7)
        ..close();
      canvas.drawPath(hl3Path, hl3);
    }
  }

  /// プリズム効果（虹色のカラーシフト）
  void _drawPrismEffect(Canvas canvas, Path vesselPath, Size size) {
    if (vesselShape < 2) return; // レベル2以上で発動

    canvas.save();
    canvas.clipPath(vesselPath);

    // プリズムの虹色反射（容器の端付近）
    final prismColors = [
      const Color(0xFFFF6B6B).withValues(alpha: 0.06 * glowIntensity),
      const Color(0xFFFFD93D).withValues(alpha: 0.05 * glowIntensity),
      const Color(0xFF6BCB77).withValues(alpha: 0.05 * glowIntensity),
      const Color(0xFF4D96FF).withValues(alpha: 0.06 * glowIntensity),
      const Color(0xFFC77DFF).withValues(alpha: 0.05 * glowIntensity),
    ];

    final cx = size.width / 2;
    final prismWidth = size.width * 0.06;

    for (int i = 0; i < prismColors.length; i++) {
      final offset = (i - 2) * prismWidth;
      final prismPaint = Paint()
        ..color = prismColors[i]
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

      // 右辺のプリズム
      canvas.drawLine(
        Offset(cx + size.width * 0.35 + offset, size.height * 0.2),
        Offset(cx + size.width * 0.15 + offset, size.height * 0.8),
        prismPaint..strokeWidth = 3,
      );
    }

    // レベル3はさらに左辺にもプリズム
    if (vesselShape >= 3) {
      for (int i = 0; i < prismColors.length; i++) {
        final offset = (i - 2) * prismWidth * 0.8;
        final prismPaint = Paint()
          ..color = prismColors[prismColors.length - 1 - i]
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
        canvas.drawLine(
          Offset(cx - size.width * 0.32 + offset, size.height * 0.25),
          Offset(cx - size.width * 0.12 + offset, size.height * 0.75),
          prismPaint..strokeWidth = 2.5,
        );
      }
    }

    canvas.restore();
  }

  /// 容器の輪郭（キラリとした縁取り）
  void _drawVesselOutline(Canvas canvas, Path vesselPath, Size size) {
    // 外側のソフトな光
    final softOutline = Paint()
      ..color = accentColor.withValues(alpha: 0.15 + glowIntensity * 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawPath(vesselPath, softOutline);

    // メインの輪郭線
    final outlinePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          crystalBase.withValues(alpha: 0.6 + glowIntensity * 0.2),
          accentColor.withValues(alpha: 0.3 + glowIntensity * 0.15),
          crystalBase.withValues(alpha: 0.5 + glowIntensity * 0.1),
        ],
      ).createShader(Rect.fromLTRB(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(vesselPath, outlinePaint);
  }

  /// 上部の装飾（容器の口部分）
  void _drawTopDecoration(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final neckY = size.height * 0.10;
    final neckWidth = size.width * 0.18;

    // 口のリム（光る縁）
    final rimPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withValues(alpha: 0.3 + glowIntensity * 0.2),
          accentColor.withValues(alpha: 0.2),
          Colors.white.withValues(alpha: 0.3 + glowIntensity * 0.2),
        ],
      ).createShader(Rect.fromLTRB(cx - neckWidth - 4, neckY - 3, cx + neckWidth + 4, neckY + 3))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(cx - neckWidth - 2, neckY),
      Offset(cx + neckWidth + 2, neckY),
      rimPaint,
    );

    // 追加のキラリ光点
    final sparkPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.5 + glowIntensity * 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(Offset(cx - neckWidth - 2, neckY), 2.5, sparkPaint);
    canvas.drawCircle(Offset(cx + neckWidth + 2, neckY), 2.5, sparkPaint);

    // vesselShape 3: ダイヤモンドの冠
    if (vesselShape >= 3) {
      final crownPaint = Paint()
        ..color = accentColor.withValues(alpha: 0.3 + glowIntensity * 0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

      // 小さなダイヤ型の飾り
      for (int i = 0; i < 3; i++) {
        final dx = cx + (i - 1) * 12.0;
        final dy = neckY - 8;
        final dSize = 3.0;
        final diamondPath = Path()
          ..moveTo(dx, dy - dSize)
          ..lineTo(dx + dSize * 0.6, dy)
          ..lineTo(dx, dy + dSize)
          ..lineTo(dx - dSize * 0.6, dy)
          ..close();
        canvas.drawPath(diamondPath, crownPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CrystalVesselPainter oldDelegate) => true;
}
