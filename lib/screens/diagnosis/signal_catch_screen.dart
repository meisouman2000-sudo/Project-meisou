import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_theme.dart';
import '../../models/user_type.dart';
import '../main_navigation.dart';
import 'diagnosis_result_screen.dart';

/// 診断ミニゲーム「シグナル・キャッチ」
/// Go/No-Go課題（45秒）で注意制御パターンを分析
class SignalCatchScreen extends StatefulWidget {
  const SignalCatchScreen({super.key});

  @override
  State<SignalCatchScreen> createState() => _SignalCatchScreenState();
}

class _SignalCatchScreenState extends State<SignalCatchScreen>
    with TickerProviderStateMixin {
  // ゲーム状態
  bool _isPlaying = false;
  bool _showIntro = true;
  bool _gameFinished = false;

  // タイマー
  int _remainingSeconds = 15;
  Timer? _gameTimer;
  Timer? _stimulusTimer;

  // 刺激の状態
  bool _showStimulus = false;
  bool _isGoStimulus = true; // true = 青い円(Go), false = 赤い×(No-Go)
  bool _responded = false;   // 現在の刺激に既に反応したか

  // スコア
  int _omissionErrors = 0;   // 見逃し（Go刺激にタップしなかった）
  int _commissionErrors = 0; // お手つき（No-Go刺激にタップした）
  int _correctGo = 0;        // 正解Goタップ
  int _correctNoGo = 0;      // 正解NoGo見送り
  int _totalTrials = 0;

  // アニメーション
  late AnimationController _stimulusAnimController;
  late Animation<double> _stimulusScaleAnim;
  late AnimationController _feedbackController;
  late Animation<double> _feedbackAnim;

  // フィードバック表示
  String _feedbackText = '';
  Color _feedbackColor = Colors.transparent;

  final Random _random = Random();

  @override
  void initState() {
    super.initState();

    _stimulusAnimController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _stimulusScaleAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _stimulusAnimController, curve: Curves.elasticOut),
    );

    _feedbackController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _feedbackAnim = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _feedbackController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _stimulusTimer?.cancel();
    _stimulusAnimController.dispose();
    _feedbackController.dispose();
    super.dispose();
  }

  void _startGame() {
    setState(() {
      _showIntro = false;
      _isPlaying = true;
      _remainingSeconds = 15;
    });

    // ゲームタイマー（1秒ごと）
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _remainingSeconds--;
      });
      if (_remainingSeconds <= 0) {
        _endGame();
      }
    });

    // 最初の刺激を表示
    _showNextStimulus();
  }

  void _showNextStimulus() {
    if (!_isPlaying) return;

    // 前の刺激でGoに反応しなかった場合 → Omission Error
    if (_showStimulus && _isGoStimulus && !_responded) {
      _omissionErrors++;
      _showFeedback('見逃し…', const Color(0xFF6699CC));
    }
    // No-Go刺激をスルーできた場合 → Correct NoGo
    if (_showStimulus && !_isGoStimulus && !_responded) {
      _correctNoGo++;
    }

    // 新しい刺激を生成
    _totalTrials++;
    _responded = false;

    // Go:NoGo = 7:3 の割合（Go多めでNo-Goの抑制を試す）
    _isGoStimulus = _random.nextDouble() < 0.7;

    setState(() {
      _showStimulus = true;
    });
    _stimulusAnimController.forward(from: 0);

    // 刺激表示時間（1.2〜2.0秒）の後に次の刺激
    final displayTime = 1200 + _random.nextInt(800);
    _stimulusTimer?.cancel();
    _stimulusTimer = Timer(Duration(milliseconds: displayTime), () {
      setState(() {
        _showStimulus = false;
      });
      // インターバル（0.3〜0.6秒）
      final interval = 300 + _random.nextInt(300);
      _stimulusTimer = Timer(Duration(milliseconds: interval), () {
        _showNextStimulus();
      });
    });
  }

  void _onTap() {
    if (!_isPlaying || !_showStimulus || _responded) return;

    _responded = true;
    HapticFeedback.lightImpact();

    if (_isGoStimulus) {
      // Go刺激にタップ → 正解！
      _correctGo++;
      _showFeedback('ナイス！', const Color(0xFF4CAF50));
    } else {
      // No-Go刺激にタップ → お手つき！
      _commissionErrors++;
      HapticFeedback.heavyImpact();
      _showFeedback('お手つき！', const Color(0xFFFF6B6B));
    }
  }

  void _showFeedback(String text, Color color) {
    setState(() {
      _feedbackText = text;
      _feedbackColor = color;
    });
    _feedbackController.forward(from: 0);
  }

  void _endGame() {
    _gameTimer?.cancel();
    _stimulusTimer?.cancel();

    // 最後の刺激の処理
    if (_showStimulus && _isGoStimulus && !_responded) {
      _omissionErrors++;
    }
    if (_showStimulus && !_isGoStimulus && !_responded) {
      _correctNoGo++;
    }

    final result = DiagnosisResult(
      omissionErrors: _omissionErrors,
      commissionErrors: _commissionErrors,
      correctGo: _correctGo,
      correctNoGo: _correctNoGo,
      totalTrials: _totalTrials,
    );

    setState(() {
      _isPlaying = false;
      _gameFinished = true;
      _showStimulus = false;
    });

    // 結果画面へ
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => DiagnosisResultScreen(result: result),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showIntro) {
      return _buildIntroScreen();
    }
    return _buildGameScreen();
  }

  /// イントロ画面（ルール説明）
  Widget _buildIntroScreen() {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // タイトル
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFF5FA8D3), Color(0xFFFFAA5C)],
                ).createShader(bounds),
                child: const Text(
                  'シグナル・キャッチ',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Catch the Spark',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 48),

              // ルール説明
              _ruleCard(
                Icons.circle_rounded,
                '青い円が出たらタップ！',
                'Go（反応する）',
                const Color(0xFF5FA8D3),
              ),
              const SizedBox(height: 16),
              _ruleCard(
                Icons.close_rounded,
                '赤い×が出たらタップしない！',
                'No-Go（我慢する）',
                const Color(0xFFFF6B6B),
              ),
              const SizedBox(height: 16),
              _ruleCard(
                Icons.timer_rounded,
                '15秒間の集中テスト',
                'リラックスして挑戦しよう',
                AppColors.accent,
              ),

              const SizedBox(height: 48),

              // 開始ボタン
              Container(
                width: double.infinity,
                height: 60,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    _startGame();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    'ゲームスタート！',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // スキップボタン
              TextButton(
                onPressed: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) => const MainNavigation(
                        userType: UserType.diver,
                      ),
                    ),
                    (route) => false,
                  );
                },
                child: Text(
                  '診断をスキップ',
                  style: TextStyle(
                    color: AppColors.textSecondary.withValues(alpha: 0.6),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ruleCard(IconData icon, String title, String subtitle, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ゲームプレイ画面
  Widget _buildGameScreen() {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: GestureDetector(
        onTap: _onTap,
        behavior: HitTestBehavior.opaque,
        child: SafeArea(
          child: Stack(
            children: [
              // スキップボタン（右上）
              Positioned(
                top: 8,
                right: 8,
                child: TextButton(
                  onPressed: () {
                    _gameTimer?.cancel();
                    _stimulusTimer?.cancel();
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => const MainNavigation(
                          userType: UserType.diver,
                        ),
                      ),
                      (route) => false,
                    );
                  },
                  child: Text(
                    'スキップ',
                    style: TextStyle(
                      color: AppColors.textSecondary.withValues(alpha: 0.5),
                      fontSize: 13,
                    ),
                  ),
                ),
              ),

              // タイマーバー（上部）
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: _buildTimerBar(),
              ),

              // 刺激表示エリア（中央）
              Center(
                child: _showStimulus
                    ? AnimatedBuilder(
                        animation: _stimulusScaleAnim,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _stimulusScaleAnim.value,
                            child: _isGoStimulus
                                ? _buildGoStimulus()
                                : _buildNoGoStimulus(),
                          );
                        },
                      )
                    : const SizedBox.shrink(),
              ),

              // フィードバックテキスト
              Positioned(
                bottom: 120,
                left: 0,
                right: 0,
                child: AnimatedBuilder(
                  animation: _feedbackAnim,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _feedbackAnim.value.clamp(0.0, 1.0),
                      child: Transform.translate(
                        offset: Offset(0, -20 * (1 - _feedbackAnim.value)),
                        child: Text(
                          _feedbackText,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: _feedbackColor,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // 残り時間（下部）
              Positioned(
                bottom: 60,
                left: 0,
                right: 0,
                child: Text(
                  '$_remainingSeconds秒',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: _remainingSeconds <= 10
                        ? const Color(0xFFFF6B6B)
                        : AppColors.textSecondary.withValues(alpha: 0.5),
                  ),
                ),
              ),

              // ゲーム終了時のオーバーレイ
              if (_gameFinished)
                Container(
                  color: Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.8),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 48,
                          color: AppColors.accent,
                        ),
                        SizedBox(height: 16),
                        Text(
                          '分析中...',
                          style: TextStyle(
                            fontSize: 20,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimerBar() {
    return Column(
      children: [
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _remainingSeconds / 15.0,
              backgroundColor: AppColors.surfaceLight,
              valueColor: AlwaysStoppedAnimation<Color>(
                _remainingSeconds <= 10
                    ? const Color(0xFFFF6B6B)
                    : AppColors.accent,
              ),
              minHeight: 6,
            ),
          ),
        ),
      ],
    );
  }

  /// Go刺激：青い円
  Widget _buildGoStimulus() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [
            Color(0xFF7BC4E8),
            Color(0xFF5FA8D3),
            Color(0xFF3D8AB8),
          ],
          stops: [0.0, 0.5, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5FA8D3).withValues(alpha: 0.6),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
    );
  }

  /// No-Go刺激：赤い×
  Widget _buildNoGoStimulus() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF6B6B).withValues(alpha: 0.5),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      child: CustomPaint(
        painter: _CrossPainter(),
        size: const Size(120, 120),
      ),
    );
  }
}

/// 赤い×のカスタムペインター
class _CrossPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFF6B6B)
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final shadowPaint = Paint()
      ..color = const Color(0xFFFF6B6B).withValues(alpha: 0.3)
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    final margin = size.width * 0.2;

    // グロー
    canvas.drawLine(
      Offset(margin, margin),
      Offset(size.width - margin, size.height - margin),
      shadowPaint,
    );
    canvas.drawLine(
      Offset(size.width - margin, margin),
      Offset(margin, size.height - margin),
      shadowPaint,
    );

    // 本体
    canvas.drawLine(
      Offset(margin, margin),
      Offset(size.width - margin, size.height - margin),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - margin, margin),
      Offset(margin, size.height - margin),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
