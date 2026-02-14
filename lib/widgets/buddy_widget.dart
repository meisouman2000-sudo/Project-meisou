import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

/// ネリのバディタイプ
enum BuddyType {
  diver,  // ダイバー（不注意優勢型）
  racer,  // レーサー（衝動型）
}

/// ネリの状態
enum BuddyMood {
  normal,    // 通常（穏やかに漂う）
  tired,     // 疲れている（暗く沈む）
  focused,   // 集中（コアが強く輝く）
  happy,     // 嬉しい（ぷるん！と震え、触手が踊る）
}

/// ============================================================
/// バディウィジェット「ネリ（Neri）」
/// コンセプト: 宇宙くらげの精霊
///
/// 深い海を漂うように静かに浮遊する、透明感のある
/// クラゲの精霊。瞑想の呼吸に合わせて触手がゆらめき、
/// 体内のコアが心拍のように明滅する。
/// 成長するとコアの光が強くなり、触手が増え、
/// 体が澄み切った星空のように輝く。
/// ============================================================
class NeriWidget extends StatefulWidget {
  final String message;
  final BuddyType type;
  final BuddyMood mood;
  final int level; // 1〜10
  final VoidCallback? onTap;

  const NeriWidget({
    super.key,
    this.message = '今日も一緒にがんばろうね',
    this.type = BuddyType.diver,
    this.mood = BuddyMood.normal,
    this.level = 5,
    this.onTap,
  });

  @override
  State<NeriWidget> createState() => _NeriWidgetState();
}

class _NeriWidgetState extends State<NeriWidget> with TickerProviderStateMixin {
  // ゆっくり浮遊する呼吸アニメーション
  late AnimationController _breathController;
  late Animation<double> _breathAnimation;

  // コアの明滅アニメーション
  late AnimationController _coreController;
  late Animation<double> _coreAnimation;

  // タップ時の「むにゅっ」アニメーション
  late AnimationController _squishController;
  late Animation<double> _squishXAnimation;
  late Animation<double> _squishYAnimation;

  // ぷるんアニメーション（報酬・嬉しい時）
  late AnimationController _wiggleController;
  late Animation<double> _wiggleAnimation;

  // 触手の揺れアニメーション
  late AnimationController _armSwayController;
  late Animation<double> _armSwayAnimation;

  @override
  void initState() {
    super.initState();

    // 呼吸アニメーション（ゆらぎ — クラゲの浮遊感）
    _breathController = AnimationController(
      duration: const Duration(milliseconds: 4500),
      vsync: this,
    )..repeat(reverse: true);
    _breathAnimation = Tween<double>(begin: -8, end: 8).animate(
      CurvedAnimation(parent: _breathController, curve: Curves.easeInOut),
    );

    // コアの明滅（心拍リズム）
    _coreController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat(reverse: true);
    _coreAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _coreController, curve: Curves.easeInOut),
    );

    // タップ時のむにゅっ
    _squishController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _squishXAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.12), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 1.12, end: 0.92), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 0.92, end: 1.04), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 1.04, end: 1.0), weight: 25),
    ]).animate(CurvedAnimation(parent: _squishController, curve: Curves.easeOut));
    _squishYAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.88), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 0.88, end: 1.1), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 1.1, end: 0.97), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 0.97, end: 1.0), weight: 25),
    ]).animate(CurvedAnimation(parent: _squishController, curve: Curves.easeOut));

    // ぷるんアニメ
    _wiggleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _wiggleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 0.06), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.06, end: -0.06), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -0.06, end: 0.03), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.03, end: -0.02), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -0.02, end: 0), weight: 20),
    ]).animate(CurvedAnimation(parent: _wiggleController, curve: Curves.easeOut));

    // 触手の揺れ（水中のゆらめき）
    _armSwayController = AnimationController(
      duration: const Duration(milliseconds: 3800),
      vsync: this,
    )..repeat(reverse: true);
    _armSwayAnimation = Tween<double>(begin: -0.12, end: 0.12).animate(
      CurvedAnimation(parent: _armSwayController, curve: Curves.easeInOut),
    );

    if (widget.mood == BuddyMood.happy) {
      _wiggleController.repeat();
    }
    if (widget.mood == BuddyMood.tired) {
      _breathController.duration = const Duration(milliseconds: 6000);
    }
  }

  @override
  void dispose() {
    _breathController.dispose();
    _coreController.dispose();
    _squishController.dispose();
    _wiggleController.dispose();
    _armSwayController.dispose();
    super.dispose();
  }

  void _onTap() {
    HapticFeedback.lightImpact();
    _squishController.forward(from: 0);
    widget.onTap?.call();
  }

  // レベルに応じた透明度
  double get _bodyOpacity => 0.5 + (widget.level / 10.0) * 0.4;

  // レベルに応じたコアの強さ
  double get _coreIntensity => 0.3 + (widget.level / 10.0) * 0.7;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 吹き出しメッセージ
        _buildSpeechBubble(),
        const SizedBox(height: 12),
        // ネリ本体
        GestureDetector(
          onTap: _onTap,
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _breathAnimation,
              _squishXAnimation,
              _squishYAnimation,
              _wiggleAnimation,
              _coreAnimation,
              _armSwayAnimation,
            ]),
            builder: (context, child) {
              final squishX = _squishController.isAnimating ? _squishXAnimation.value : 1.0;
              final squishY = _squishController.isAnimating ? _squishYAnimation.value : 1.0;
              final wiggle = _wiggleController.isAnimating ? _wiggleAnimation.value : 0.0;
              final floatY = _breathAnimation.value;
              final tiredSquish = widget.mood == BuddyMood.tired ? 0.9 : 1.0;
              final tiredStretch = widget.mood == BuddyMood.tired ? 1.08 : 1.0;

              return Transform.translate(
                offset: Offset(0, floatY),
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.diagonal3Values(
                    squishX * tiredStretch, squishY * tiredSquish, 1.0,
                  )..rotateZ(wiggle),
                  child: SizedBox(
                    width: 210,
                    height: 280,
                    child: CustomPaint(
                      painter: _NeriJellyfishPainter(
                        bodyOpacity: _bodyOpacity,
                        coreIntensity: _coreIntensity * _coreAnimation.value,
                        mood: widget.mood,
                        level: widget.level,
                        tentacleSway: _armSwayAnimation.value,
                        breathPhase: _breathAnimation.value / 8.0,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSpeechBubble() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 260),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFB39DDB).withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFB39DDB).withValues(alpha: 0.08),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Text(
        widget.message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 13,
          color: AppColors.textPrimary,
          height: 1.6,
        ),
      ),
    );
  }
}

/// ============================================================
/// ネリのカスタムペインター — 宇宙くらげの精霊
///
/// 描画順序:
///   1. 浮遊パーティクル（背景の光の粒）
///   2. 触手のグロー（柔らかい発光）
///   3. 触手本体（透明感のある線）
///   4. ベル（頭蓋）の外側グロー
///   5. ベル本体（半透明グラデーション）
///   6. ベル内部のコア（心拍で明滅）
///   7. 顔（大きなキラキラ目、ほっぺ、口）
///   8. 頭のクラウンドット
///   9. ベルのハイライト
/// ============================================================
class _NeriJellyfishPainter extends CustomPainter {
  final double bodyOpacity;
  final double coreIntensity;
  final BuddyMood mood;
  final int level;
  final double tentacleSway;
  final double breathPhase; // -1.0 〜 1.0

  // カラーパレット
  static const Color _bellColor = Color(0xFFD1C4E9);       // ラベンダー
  static const Color _bellColorDeep = Color(0xFFB39DDB);    // 深いラベンダー
  static const Color _coreColor = Color(0xFF80DEEA);         // シアン
  static const Color _coreColorWarm = Color(0xFFCE93D8);     // ピンクパープル
  static const Color _tentacleColor = Color(0xFFB39DDB);     // 触手ラベンダー
  static const Color _cheekColor = Color(0xFFF48FB1);        // ピンクのほっぺ
  static const Color _particleColor = Color(0xFFE1BEE7);     // パーティクル

  _NeriJellyfishPainter({
    required this.bodyOpacity,
    required this.coreIntensity,
    required this.mood,
    required this.level,
    required this.tentacleSway,
    required this.breathPhase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    // ベル（頭）の中心Y
    final bellCenterY = size.height * 0.32;
    // ベルの半径
    final bellRadiusX = size.width * 0.32;
    final bellRadiusY = size.height * 0.22;
    // 触手の開始Y（ベルの下端）
    final tentacleStartY = bellCenterY + bellRadiusY * 0.85;

    // ==================================================
    // 1. 浮遊パーティクル（生命感のある光の粒子）
    // ==================================================
    _drawParticles(canvas, cx, bellCenterY, size);

    // ==================================================
    // 2-3. 触手（水中でゆらめく透明な触手）
    // ==================================================
    _drawTentacles(canvas, cx, tentacleStartY, bellRadiusX, size);

    // ==================================================
    // 4. ベルの外側グロー
    // ==================================================
    final glowPaint = Paint()
      ..color = _coreColor.withValues(alpha: 0.12 * coreIntensity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 35);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, bellCenterY),
        width: bellRadiusX * 2.8,
        height: bellRadiusY * 2.8,
      ),
      glowPaint,
    );

    // ==================================================
    // 5. ベル本体（半透明のドーム）
    // ==================================================
    _drawBell(canvas, cx, bellCenterY, bellRadiusX, bellRadiusY);

    // ==================================================
    // 6. コア（心拍で明滅する光の核）
    // ==================================================
    _drawCore(canvas, cx, bellCenterY);

    // ==================================================
    // 7. 顔（目、ほっぺ、口）
    // ==================================================
    _drawFace(canvas, cx, bellCenterY, bellRadiusX, bellRadiusY);

    // ==================================================
    // 8. クラウンドット（ベルの上にある冠状の点）
    // ==================================================
    _drawCrownDots(canvas, cx, bellCenterY, bellRadiusX, bellRadiusY);

    // ==================================================
    // 9. ハイライト
    // ==================================================
    _drawHighlights(canvas, cx, bellCenterY, bellRadiusX, bellRadiusY);
  }

  /// ベル（頭のドーム）を描画
  void _drawBell(Canvas canvas, double cx, double cy, double rx, double ry) {
    // ベルのパス（上半分は丸く、下半分はゆるやかな波型）
    final bellPath = Path();
    final top = cy - ry;
    final bottom = cy + ry * 0.85;

    // 頂点からスタート
    bellPath.moveTo(cx, top);
    // 右肩のカーブ
    bellPath.cubicTo(
      cx + rx * 0.7, top,
      cx + rx, cy - ry * 0.3,
      cx + rx, cy + ry * 0.2,
    );
    // 右の裾（波型のフリル）
    bellPath.cubicTo(
      cx + rx, bottom,
      cx + rx * 0.5, bottom + 6,
      cx + rx * 0.3, bottom - 2,
    );
    // 中央のフリル
    bellPath.quadraticBezierTo(cx + rx * 0.12, bottom + 5, cx, bottom - 3);
    bellPath.quadraticBezierTo(cx - rx * 0.12, bottom + 5, cx - rx * 0.3, bottom - 2);
    // 左の裾
    bellPath.cubicTo(
      cx - rx * 0.5, bottom + 6,
      cx - rx, bottom,
      cx - rx, cy + ry * 0.2,
    );
    // 左肩のカーブ
    bellPath.cubicTo(
      cx - rx, cy - ry * 0.3,
      cx - rx * 0.7, top,
      cx, top,
    );
    bellPath.close();

    final opacity = bodyOpacity.clamp(0.0, 1.0);

    // ベルのグラデーション塗り（半透明）
    final bellPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          _bellColor.withValues(alpha: opacity * 0.7),
          _bellColorDeep.withValues(alpha: opacity * 0.85),
          _bellColor.withValues(alpha: opacity * 0.5),
        ],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(Rect.fromLTRB(cx - rx, top, cx + rx, bottom));
    canvas.drawPath(bellPath, bellPaint);

    // 内側のグラデーション（奥行き感）
    final innerGlow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.3),
        radius: 0.8,
        colors: [
          Colors.white.withValues(alpha: 0.15),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromCenter(center: Offset(cx, cy - ry * 0.2), width: rx * 1.6, height: ry * 1.6),
      );
    canvas.drawPath(bellPath, innerGlow);

    // ベルの輪郭線（繊細なラベンダー）
    final outlinePaint = Paint()
      ..color = _bellColorDeep.withValues(alpha: opacity * 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawPath(bellPath, outlinePaint);
  }

  /// コア（ベル中央で明滅する光の核）
  void _drawCore(Canvas canvas, double cx, double cy) {
    final coreY = cy + 2;
    final coreRadius = 10.0 + (level * 0.8);

    // 外側の発光
    final outerGlow = Paint()
      ..color = _coreColor.withValues(alpha: 0.15 * coreIntensity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 25);
    canvas.drawCircle(Offset(cx, coreY), coreRadius * 2.5, outerGlow);

    // 中間の発光
    final midGlow = Paint()
      ..color = _coreColorWarm.withValues(alpha: 0.2 * coreIntensity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(Offset(cx, coreY), coreRadius * 1.6, midGlow);

    // コア本体（シアン→白のグラデーション）
    final corePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.9 * coreIntensity),
          _coreColor.withValues(alpha: 0.6 * coreIntensity),
          _coreColorWarm.withValues(alpha: 0.2 * coreIntensity),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(
        Rect.fromCircle(center: Offset(cx, coreY), radius: coreRadius),
      );
    canvas.drawCircle(Offset(cx, coreY), coreRadius, corePaint);
  }

  /// 触手を描画（水中でゆらめく）
  void _drawTentacles(Canvas canvas, double cx, double startY, double bellWidth, Size size) {
    // 触手の数とスタイルはレベルに応じて変化
    final tentacleCount = 5 + (level ~/ 3); // Lv1:5本、Lv10:8本
    final maxLength = size.height * 0.42;
    final opacity = bodyOpacity.clamp(0.0, 1.0);

    for (int i = 0; i < tentacleCount; i++) {
      final t = (i / (tentacleCount - 1)) * 2 - 1; // -1.0 ~ 1.0
      final baseX = cx + t * bellWidth * 0.75;
      // 各触手ごとにわずかに異なる揺れ位相
      final phase = tentacleSway + (i * 0.3);
      // 長さ: 中央が長く、端が短い
      final lengthFactor = 1.0 - (t.abs() * 0.35);
      final length = maxLength * lengthFactor;

      // 触手の太さグラデーション
      final isCenterTentacle = (i == tentacleCount ~/ 2);

      // 触手のグロー（柔らかい発光）
      final glowPaint = Paint()
        ..color = _coreColor.withValues(alpha: 0.06 * coreIntensity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isCenterTentacle ? 8.0 : 5.0
        ..strokeCap = StrokeCap.round;

      final tentaclePath = _buildTentaclePath(
        baseX, startY, length, phase, t,
      );
      canvas.drawPath(tentaclePath, glowPaint);

      // 触手本体
      final tentaclePaint = Paint()
        ..color = _tentacleColor.withValues(alpha: opacity * 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isCenterTentacle ? 3.0 : 2.0
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(tentaclePath, tentaclePaint);

      // 触手の先端に小さな光の玉
      if (level > 3 && i % 2 == 0) {
        final endPoint = _getTentacleEndPoint(baseX, startY, length, phase, t);
        canvas.drawCircle(
          endPoint,
          2.5,
          Paint()
            ..color = _coreColor.withValues(alpha: 0.4 * coreIntensity)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
        );
      }
    }
  }

  /// 触手の経路を構築
  Path _buildTentaclePath(double startX, double startY, double length, double phase, double lateralBias) {
    final path = Path();
    path.moveTo(startX, startY);

    final swayAmount = 12.0 + (lateralBias.abs() * 8);

    // 3つのベジェセグメントで自然なカーブ
    final cp1x = startX + sin(phase) * swayAmount;
    final cp1y = startY + length * 0.33;
    final cp2x = startX - sin(phase + 1.2) * swayAmount * 0.8;
    final cp2y = startY + length * 0.66;
    final endX = startX + sin(phase + 2.0) * swayAmount * 0.5 + lateralBias * 8;
    final endY = startY + length;

    path.cubicTo(cp1x, cp1y, cp2x, cp2y, endX, endY);
    return path;
  }

  /// 触手の終端座標を取得
  Offset _getTentacleEndPoint(double startX, double startY, double length, double phase, double lateralBias) {
    final swayAmount = 12.0 + (lateralBias.abs() * 8);
    final endX = startX + sin(phase + 2.0) * swayAmount * 0.5 + lateralBias * 8;
    final endY = startY + length;
    return Offset(endX, endY);
  }

  /// 顔を描画
  void _drawFace(Canvas canvas, double cx, double cy, double rx, double ry) {
    final eyeY = cy - ry * 0.1;
    final eyeSpacing = rx * 0.38;
    final eyeRadius = 8.5;

    if (mood == BuddyMood.tired) {
      // 疲れ → 横一文字の眠い目
      final tiredPaint = Paint()
        ..color = const Color(0xFF5C4580).withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;

      for (final ox in [cx - eyeSpacing, cx + eyeSpacing]) {
        canvas.drawLine(
          Offset(ox - eyeRadius * 0.7, eyeY),
          Offset(ox + eyeRadius * 0.7, eyeY),
          tiredPaint,
        );
      }
    } else if (mood == BuddyMood.happy) {
      // 嬉しい →  ∪型の笑い目
      final smilePaint = Paint()
        ..color = const Color(0xFF5C4580)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round;

      for (final ox in [cx - eyeSpacing, cx + eyeSpacing]) {
        final path = Path();
        path.moveTo(ox - eyeRadius * 0.75, eyeY - 2);
        path.quadraticBezierTo(ox, eyeY + eyeRadius * 0.9, ox + eyeRadius * 0.75, eyeY - 2);
        canvas.drawPath(path, smilePaint);
      }
    } else {
      // 通常 & 集中 → 大きな丸い目
      for (final ox in [cx - eyeSpacing, cx + eyeSpacing]) {
        // 白目
        canvas.drawCircle(
          Offset(ox, eyeY),
          eyeRadius + 1.5,
          Paint()..color = Colors.white.withValues(alpha: 0.92),
        );
        // 瞳（深い紫）
        canvas.drawCircle(
          Offset(ox, eyeY + 0.5),
          eyeRadius,
          Paint()..color = const Color(0xFF4A2D7A),
        );
        // 瞳孔
        canvas.drawCircle(
          Offset(ox, eyeY + 1),
          eyeRadius * 0.5,
          Paint()..color = const Color(0xFF1A0A3E),
        );
        // 大ハイライト（キラッ ✦）
        canvas.drawCircle(
          Offset(ox + eyeRadius * 0.3, eyeY - eyeRadius * 0.28),
          eyeRadius * 0.35,
          Paint()..color = Colors.white.withValues(alpha: 0.95),
        );
        // 小ハイライト
        canvas.drawCircle(
          Offset(ox - eyeRadius * 0.2, eyeY + eyeRadius * 0.3),
          eyeRadius * 0.16,
          Paint()..color = Colors.white.withValues(alpha: 0.65),
        );
      }

      // 集中モード → 十字キラキラ追加
      if (mood == BuddyMood.focused) {
        final sparkPaint = Paint()
          ..color = Colors.white.withValues(alpha: 0.8)
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;

        for (final ox in [cx - eyeSpacing, cx + eyeSpacing]) {
          final s = eyeRadius * 0.55;
          final sc = Offset(ox + eyeRadius * 0.3, eyeY - eyeRadius * 0.28);
          canvas.drawLine(Offset(sc.dx - s, sc.dy), Offset(sc.dx + s, sc.dy), sparkPaint);
          canvas.drawLine(Offset(sc.dx, sc.dy - s), Offset(sc.dx, sc.dy + s), sparkPaint);
        }
      }
    }

    // ====== ほっぺ ======
    final cheekY = eyeY + eyeRadius * 1.2;
    final cheekSpacing = eyeSpacing + eyeRadius * 0.4;
    final cheekPaint = Paint()
      ..color = _cheekColor.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - cheekSpacing, cheekY), width: rx * 0.22, height: ry * 0.08),
      cheekPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx + cheekSpacing, cheekY), width: rx * 0.22, height: ry * 0.08),
      cheekPaint,
    );

    // ====== 口 ======
    final mouthY = cheekY + 2;
    if (mood == BuddyMood.tired) {
      // 疲れ: 小さな波線
      final mp = Paint()
        ..color = const Color(0xFF5C4580).withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round;
      final mPath = Path()
        ..moveTo(cx - 4, mouthY + 2)
        ..quadraticBezierTo(cx, mouthY, cx + 4, mouthY + 2);
      canvas.drawPath(mPath, mp);
    } else if (mood == BuddyMood.happy) {
      // 嬉しい: 大きな笑顔
      final mw = rx * 0.22;
      final mPath = Path()
        ..moveTo(cx - mw, mouthY - 1)
        ..quadraticBezierTo(cx, mouthY + 10, cx + mw, mouthY - 1)
        ..close();
      canvas.drawPath(mPath, Paint()..color = const Color(0xFFCE93D8).withValues(alpha: 0.6));
      canvas.drawPath(
        mPath,
        Paint()
          ..color = const Color(0xFF5C4580).withValues(alpha: 0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    } else {
      // 通常: 小さなω口
      final mw = rx * 0.12;
      final mp = Paint()
        ..color = const Color(0xFF5C4580).withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round;
      final mPath = Path()
        ..moveTo(cx - mw, mouthY)
        ..quadraticBezierTo(cx - mw * 0.3, mouthY + 4, cx, mouthY + 2)
        ..quadraticBezierTo(cx + mw * 0.3, mouthY + 4, cx + mw, mouthY);
      canvas.drawPath(mPath, mp);
    }
  }

  /// ベル上部のクラウンドット（王冠状の小さな突起）
  void _drawCrownDots(Canvas canvas, double cx, double cy, double rx, double ry) {
    final topY = cy - ry;
    final dotRadius = 3.0;
    final dotPaint = Paint()
      ..color = _bellColorDeep.withValues(alpha: bodyOpacity * 0.6);

    // 3〜5個のドット（レベルに応じて増加）
    final dotCount = 3 + (level ~/ 4);
    for (int i = 0; i < dotCount; i++) {
      final angle = -pi * 0.8 + (pi * 0.6 / (dotCount - 1)) * i;
      final dotX = cx + cos(angle) * rx * 0.55;
      final dotY = topY + sin(angle).abs() * ry * 0.25 + ry * 0.15;
      canvas.drawCircle(Offset(dotX, dotY), dotRadius, dotPaint);
    }
  }

  /// ハイライト（ベルの質感を表す白い光沢）
  void _drawHighlights(Canvas canvas, double cx, double cy, double rx, double ry) {
    // 大きなハイライト（左上）
    final bigHL = Paint()
      ..color = Colors.white.withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - rx * 0.25, cy - ry * 0.55),
        width: rx * 0.45,
        height: ry * 0.25,
      ),
      bigHL,
    );

    // 小さなハイライト（右上）
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx + rx * 0.15, cy - ry * 0.7),
        width: rx * 0.18,
        height: ry * 0.1,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.3),
    );
  }

  /// 浮遊パーティクル（背景に漂う光の粒）
  void _drawParticles(Canvas canvas, double cx, double cy, Size size) {
    if (mood == BuddyMood.tired) return;

    // 決定論的なパーティクル位置（乱数を使わないので毎フレーム安定）
    final particleCount = 6 + (level ~/ 2);
    final rng = Random(42); // 固定シードで毎回同じ位置
    final opacity = bodyOpacity * 0.45;

    for (int i = 0; i < particleCount; i++) {
      final angle = rng.nextDouble() * 2 * pi;
      final dist = 40 + rng.nextDouble() * 80;
      // breathPhaseでほんのり漂わせる
      final px = cx + cos(angle) * dist + sin(breathPhase * pi + i) * 3;
      final py = cy + sin(angle) * dist * 1.3 + cos(breathPhase * pi + i * 0.7) * 4;
      final pSize = 1.5 + rng.nextDouble() * 2.0;

      canvas.drawCircle(
        Offset(px, py),
        pSize,
        Paint()
          ..color = _particleColor.withValues(alpha: opacity * (0.3 + rng.nextDouble() * 0.5))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
    }

    // ✦ キラキラ（四角星）2〜3個
    final sparklePositions = [
      Offset(cx + 70, cy - 30),
      Offset(cx - 65, cy + 40),
      if (level > 5) Offset(cx + 50, cy + 70),
    ];

    for (final pos in sparklePositions) {
      _drawFourPointStar(
        canvas,
        Offset(pos.dx + sin(breathPhase * pi) * 2, pos.dy + cos(breathPhase * pi) * 2),
        3.5,
        Paint()..color = Colors.white.withValues(alpha: 0.65),
      );
    }
  }

  /// 4角星（キラキラ1つ）
  void _drawFourPointStar(Canvas canvas, Offset center, double size, Paint paint) {
    final path = Path();
    path.moveTo(center.dx, center.dy - size);
    path.lineTo(center.dx + size * 0.25, center.dy - size * 0.25);
    path.lineTo(center.dx + size, center.dy);
    path.lineTo(center.dx + size * 0.25, center.dy + size * 0.25);
    path.lineTo(center.dx, center.dy + size);
    path.lineTo(center.dx - size * 0.25, center.dy + size * 0.25);
    path.lineTo(center.dx - size, center.dy);
    path.lineTo(center.dx - size * 0.25, center.dy - size * 0.25);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _NeriJellyfishPainter oldDelegate) {
    return oldDelegate.coreIntensity != coreIntensity ||
        oldDelegate.bodyOpacity != bodyOpacity ||
        oldDelegate.mood != mood ||
        oldDelegate.level != level ||
        oldDelegate.tentacleSway != tentacleSway ||
        oldDelegate.breathPhase != breathPhase;
  }
}
