import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_icons.dart';
import '../../models/user_type.dart';
import '../../models/game_state.dart';
import '../../widgets/crystal_gauge.dart';
import '../../services/haptic_patterns.dart';

/// リザルト画面 - 即時報酬＋EXP演出＋バッジ＋レベルアップ
class ResultScreen extends StatefulWidget {
  final int reps;              // 雑念から戻した回数
  final int durationSeconds;   // セッション時間
  final int earnedExp;         // 獲得EXP
  final bool leveledUp;        // レベルアップしたか
  final int newLevel;          // 新レベル
  final String? newBadge;      // 新しく獲得したバッジ
  final String? completedSkillName; // クリアしたスキル名
  final UserType userType;
  final GameState gameState;
  final bool isLuckyDrop;      // ラッキー・ドロップ発動

  const ResultScreen({
    super.key,
    this.reps = 12,
    this.durationSeconds = 180,
    this.earnedExp = 80,
    this.leveledUp = false,
    this.newLevel = 2,
    this.newBadge,
    this.completedSkillName,
    this.userType = UserType.diver,
    this.gameState = const GameState(),
    this.isLuckyDrop = false,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with TickerProviderStateMixin {
  late AnimationController _entryController;
  late AnimationController _expBarController;
  late AnimationController _dropController;
  late AnimationController _levelUpController;

  bool _showStats = false;
  bool _showExpBar = false;
  bool _showLevelUp = false;
  bool _showBadge = false;
  bool _showMessage = false;
  bool _showGrowthChart = false;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _expBarController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _dropController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
    _levelUpController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _playEntryAnimation();
  }

  Future<void> _playEntryAnimation() async {
    // 完了振動
    await HapticPatterns.sessionComplete();

    await Future.delayed(const Duration(milliseconds: 300));
    _entryController.forward();
    setState(() => _showStats = true);

    await Future.delayed(const Duration(milliseconds: 800));
    setState(() => _showExpBar = true);
    _expBarController.forward();

    // ラッキードロップ
    if (widget.isLuckyDrop) {
      await Future.delayed(const Duration(milliseconds: 500));
      await HapticPatterns.luckyDrop();
    }

    await Future.delayed(const Duration(milliseconds: 600));
    setState(() => _showMessage = true);

    // レベルアップ演出
    if (widget.leveledUp) {
      await Future.delayed(const Duration(milliseconds: 500));
      await HapticPatterns.levelUp();
      _levelUpController.forward();
      setState(() => _showLevelUp = true);
    }

    // バッジ獲得
    if (widget.newBadge != null) {
      await Future.delayed(const Duration(milliseconds: 500));
      await HapticPatterns.badgeEarned();
      setState(() => _showBadge = true);
    }

    // 成長グラフ（10秒間だけ表示）
    await Future.delayed(const Duration(milliseconds: 800));
    setState(() => _showGrowthChart = true);
  }

  @override
  void dispose() {
    _entryController.dispose();
    _expBarController.dispose();
    _dropController.dispose();
    _levelUpController.dispose();
    super.dispose();
  }

  Color get _accentColor => widget.userType == UserType.diver
      ? const Color(0xFF00D4FF)
      : const Color(0xFFFF8C00);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 32),

              // 完了タイトル
              AnimatedOpacity(
                opacity: _showStats ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 500),
                child: const Text(
                  'セッション完了！',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // スキルクリア通知
              if (widget.completedSkillName != null)
                AnimatedOpacity(
                  opacity: _showStats ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 500),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: _accentColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _accentColor.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(AppIcons.skillComplete, color: _accentColor, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          '「${widget.completedSkillName}」習得！',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: _accentColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // スタッツカード
              AnimatedOpacity(
                opacity: _showStats ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 600),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _statItem(AppIcons.brainEffect, '${widget.reps}', 'レップ'),
                      _divider(),
                      _statItem(AppIcons.timer, _formatDuration(widget.durationSeconds), '時間'),
                      _divider(),
                      _statItem(
                        AppIcons.exp,
                        widget.isLuckyDrop
                            ? '${widget.earnedExp * 2}'
                            : '${widget.earnedExp}',
                        widget.isLuckyDrop ? 'EXP ×2!' : 'EXP',
                      ),
                    ],
                  ),
                ),
              ),

              // ラッキードロップ
              if (widget.isLuckyDrop)
                AnimatedOpacity(
                  opacity: _showExpBar ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 400),
                  child: Container(
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF9C27B0), Color(0xFFE91E63)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(AppIcons.luckyDrop, color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'ラッキー・ドロップ！EXP 2倍ボーナス！',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 24),

              // 「光の雫」注入演出 - クリスタルゲージ
              AnimatedOpacity(
                opacity: _showExpBar ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 800),
                child: AnimatedSlide(
                  offset: _showExpBar ? Offset.zero : const Offset(0, 0.3),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOut,
                  child: CrystalGauge(
                    progress: widget.gameState.expProgress,
                    currentExp: widget.gameState.currentExp,
                    maxExp: widget.gameState.maxExp,
                    level: widget.gameState.level,
                    vesselShape: widget.gameState.vesselShape,
                    liquidClarity: widget.gameState.liquidClarity,
                    userType: widget.userType,
                    reps: widget.reps,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // レベルアップバナー
              if (widget.leveledUp)
                AnimatedOpacity(
                  opacity: _showLevelUp ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 600),
                  child: AnimatedScale(
                    scale: _showLevelUp ? 1.0 : 0.5,
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.elasticOut,
                    child: _buildLevelUpBanner(),
                  ),
                ),

              // バッジ獲得
              if (widget.newBadge != null)
                AnimatedOpacity(
                  opacity: _showBadge ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 600),
                  child: AnimatedScale(
                    scale: _showBadge ? 1.0 : 0.5,
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.elasticOut,
                    child: _buildBadgeCard(),
                  ),
                ),

              const SizedBox(height: 20),

              // 肯定的フィードバック
              AnimatedOpacity(
                opacity: _showMessage ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 500),
                child: _buildFeedbackCard(),
              ),

              // 成長グラフ（10秒間表示）
              if (_showGrowthChart) ...[
                const SizedBox(height: 16),
                _buildGrowthChart(),
              ],

              const SizedBox(height: 24),

              // 戻るボタン
              AnimatedOpacity(
                opacity: _showMessage ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 400),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accentColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'ホームに戻る',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, size: 24, color: _accentColor),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: label.contains('×2')
                ? const Color(0xFFE91E63)
                : AppColors.textSecondary,
            fontWeight: label.contains('×2')
                ? FontWeight.bold
                : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return Container(
      width: 1, height: 40,
      color: AppColors.textMuted.withValues(alpha: 0.3),
    );
  }

  /// レベルアップバナー
  Widget _buildLevelUpBanner() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_accentColor.withValues(alpha: 0.2), AppColors.surface],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _accentColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Icon(AppIcons.levelUp, color: AppColors.gold, size: 40),
          const SizedBox(height: 4),
          const Text(
            'LEVEL UP!',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.gold,
              letterSpacing: 4,
            ),
          ),
          Text(
            'Lv.${widget.newLevel} に到達！',
            style: TextStyle(
              fontSize: 14,
              color: _accentColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'この成長はあなたの脳が確実に変化している証です',
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  /// バッジ獲得カード
  Widget _buildBadgeCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Icon(AppIcons.badge, color: AppColors.gold, size: 36),
          const SizedBox(height: 4),
          const Text(
            '新しいバッジを獲得！',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.newBadge!,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.gold,
            ),
          ),
        ],
      ),
    );
  }

  /// 肯定的フィードバックカード
  Widget _buildFeedbackCard() {
    final message = GameState.positiveMessages[
        Random(widget.reps + widget.durationSeconds).nextInt(
            GameState.positiveMessages.length)];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            message,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textPrimary,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// 成長グラフ（簡易パラメータチャート）
  Widget _buildGrowthChart() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.growthChart, size: 16, color: AppColors.textPrimary),
              const SizedBox(width: 4),
              const Text(
                'あなたの脳の成長',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _parameterBar(
            widget.gameState.typeParameterIcon,
            widget.gameState.typeParameterName,
            widget.gameState.typeParameter / 100.0,
          ),
          const SizedBox(height: 8),
          _parameterBar(AppIcons.brainEffect, '集中力', (widget.gameState.level * 8).clamp(0, 100) / 100),
          const SizedBox(height: 8),
          _parameterBar(AppIcons.strength, '総レップ数', (widget.gameState.totalReps / 500).clamp(0.0, 1.0)),
        ],
      ),
    );
  }

  Widget _parameterBar(IconData icon, String label, double value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: _accentColor),
        const SizedBox(width: 8),
        SizedBox(
          width: 65,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.locked,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: value.clamp(0.0, 1.0),
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_accentColor, _accentColor.withValues(alpha: 0.6)],
                    ),
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [
                      BoxShadow(
                        color: _accentColor.withValues(alpha: 0.3),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${(value * 100).round()}',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: _accentColor,
          ),
        ),
      ],
    );
  }

  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}
