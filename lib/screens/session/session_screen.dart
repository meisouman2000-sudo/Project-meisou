import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_theme.dart';
import '../../models/user_type.dart';
import '../../models/curriculum.dart';
import '../../models/game_state.dart';
import '../../services/haptic_patterns.dart';
import '../result/result_screen.dart';

/// プレイ画面（セッション）- 瞑想の実践
/// カリキュラムに応じたガイダンスと視覚アンカーを提供
class SessionScreen extends StatefulWidget {
  final bool isEmergencyMode;
  final UserType? userType;

  const SessionScreen({
    super.key,
    this.isEmergencyMode = false,
    this.userType,
  });

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen>
    with TickerProviderStateMixin {
  late AnimationController _breathController;
  late Animation<double> _breathAnimation;
  late Timer _timer;

  int _remainingSeconds = 0;
  int _totalSeconds = 0;
  int _repCount = 0;
  bool _isRunning = false;
  bool _isPaused = false;

  CurriculumStep? _currentStep;

  @override
  void initState() {
    super.initState();
    _totalSeconds = widget.isEmergencyMode ? 30 : 180;
    _remainingSeconds = _totalSeconds;

    // カリキュラムからワークを取得
    if (widget.userType != null && !widget.isEmergencyMode) {
      final curriculum = CurriculumData.getCurriculum(widget.userType!);
      _currentStep = curriculum[0]; // 現在のフェーズの最初のワーク
      _totalSeconds = _currentStep!.durationMinutes * 60;
      _remainingSeconds = _totalSeconds;
    }

    _breathController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
    _breathAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _breathController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _breathController.dispose();
    if (_isRunning) _timer.cancel();
    super.dispose();
  }

  void _startSession() {
    setState(() {
      _isRunning = true;
      _isPaused = false;
    });
    HapticPatterns.sessionStart();
    _breathController.repeat(reverse: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
          // 残り60秒で心拍リズム通知
          if (_remainingSeconds == 60) {
            HapticPatterns.oneMinuteRemaining();
          }
          // 呼吸同期のバイブレーション（4秒サイクル）
          if (_remainingSeconds % 4 == 0) {
            HapticPatterns.breathInhale();
          } else if (_remainingSeconds % 4 == 2) {
            HapticPatterns.breathExhale();
          }
        } else {
          _timer.cancel();
          _breathController.stop();
          _onSessionComplete();
        }
      });
    });
  }

  void _pauseSession() {
    setState(() => _isPaused = true);
    _timer.cancel();
    _breathController.stop();
  }

  void _resumeSession() {
    setState(() => _isPaused = false);
    _breathController.repeat(reverse: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _timer.cancel();
          _breathController.stop();
          _onSessionComplete();
        }
      });
    });
  }

  void _addRep() {
    HapticPatterns.repComplete();
    setState(() => _repCount++);
  }

  void _onSessionComplete() {
    HapticPatterns.sessionComplete();
    // ラッキードロップ判定（10%の確率）
    final isLucky = Random().nextInt(10) == 0;
    // EXP計算
    final baseExp = (_repCount * 5) + (_totalSeconds ~/ 10);
    final earnedExp = isLucky ? baseExp * 2 : baseExp;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => ResultScreen(
          reps: _repCount,
          durationSeconds: _totalSeconds - _remainingSeconds,
          earnedExp: earnedExp,
          userType: widget.userType ?? UserType.diver,
          isLuckyDrop: isLucky,
          gameState: const GameState(),
        ),
      ),
    );
  }

  String get _timeDisplay {
    final m = _remainingSeconds ~/ 60;
    final s = _remainingSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  double get _progress => 1.0 - (_remainingSeconds / _totalSeconds);

  String get _sessionTitle {
    if (widget.isEmergencyMode) return '緊急モード';
    if (_currentStep != null) return _currentStep!.title;
    return '瞑想セッション';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // 上部バー
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                IconButton(
                  onPressed: () {
                    if (_isRunning) _timer.cancel();
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.close, color: AppColors.textSecondary),
                ),
                const Spacer(),
                Text(
                  _sessionTitle,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                const SizedBox(width: 48),
              ]),
            ),

            // ガイダンステキスト（カリキュラム対応）
            if (_currentStep != null && !_isRunning)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.15),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _currentStep!.guidanceText,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                          height: 1.8,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _currentStep!.brainEffect.split('\n').first,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            const Spacer(),
            // タイマー
            Text(
              _timeDisplay,
              style: TextStyle(
                fontSize: 56,
                fontWeight: FontWeight.w200,
                color: widget.isEmergencyMode
                    ? AppColors.emergency
                    : AppColors.accent,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 8),
            // 進捗バー
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 60),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: _progress,
                  backgroundColor: AppColors.surfaceLight,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    widget.isEmergencyMode
                        ? AppColors.emergency
                        : AppColors.accent,
                  ),
                  minHeight: 4,
                ),
              ),
            ),
            const Spacer(),
            // 視覚アンカー（呼吸）
            AnimatedBuilder(
              animation: _breathAnimation,
              builder: (context, child) {
                final scale = _isRunning && !_isPaused
                    ? _breathAnimation.value
                    : 0.6;
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: widget.isEmergencyMode
                            ? [
                                const Color(0x60FF6B6B),
                                const Color(0x20FF6B6B),
                                Colors.transparent,
                              ]
                            : [
                                const Color(0x6000D4FF),
                                const Color(0x2000D4FF),
                                Colors.transparent,
                              ],
                      ),
                    ),
                    child: Center(
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: (widget.isEmergencyMode
                                  ? AppColors.emergency
                                  : AppColors.accent)
                              .withValues(alpha: 0.15),
                          border: Border.all(
                            color: (widget.isEmergencyMode
                                    ? AppColors.emergency
                                    : AppColors.accent)
                                .withValues(alpha: 0.5),
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            _isRunning && !_isPaused
                                ? (_breathAnimation.value > 0.8
                                    ? '吸う'
                                    : '吐く')
                                : '●',
                            style: TextStyle(
                              fontSize: 16,
                              color: widget.isEmergencyMode
                                  ? AppColors.emergency
                                  : AppColors.accent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const Spacer(),
            // Rep カウンター
            if (_isRunning) ...[
              const Text(
                '雑念カウンター（Rep）',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _addRep,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(alpha: 0.15),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.5),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        '+1',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        '$_repCount Rep',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.primaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '雑念が浮かんだらタップ！\n脳が元気な証拠だよ',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                  height: 1.4,
                ),
              ),
            ],
            const Spacer(),
            // 操作ボタン
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: _buildControlButton(),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton() {
    if (!_isRunning) {
      return _actionButton(
        'セッション開始',
        AppColors.primaryGradient,
        _startSession,
      );
    } else if (_isPaused) {
      return Row(children: [
        Expanded(
          child: _actionButton(
            '再開',
            AppColors.primaryGradient,
            _resumeSession,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _actionButton(
            '終了',
            AppColors.emergencyGradient,
            _onSessionComplete,
          ),
        ),
      ]);
    } else {
      return _actionButton(
        '一時停止',
        LinearGradient(
          colors: [AppColors.surfaceLight, AppColors.surface],
        ),
        _pauseSession,
      );
    }
  }

  Widget _actionButton(String label, Gradient gradient, VoidCallback onTap) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
