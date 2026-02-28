import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_icons.dart';
import '../../models/user_type.dart';
import '../../models/game_state.dart';
import '../../widgets/buddy_widget.dart';
import '../../widgets/crystal_gauge.dart';

/// ホーム画面 - デイリークエスト＆パラメータ可視化
class HomeScreen extends StatefulWidget {
  final UserType userType;
  final GameState gameState;

  const HomeScreen({
    super.key,
    this.userType = UserType.diver,
    this.gameState = const GameState(),
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tapCount = 0;

  Color get _accentColor => widget.userType == UserType.diver
      ? const Color(0xFF6EC1E4)
      : const Color(0xFFE4A06E);

  Color get _brightAccent => widget.userType == UserType.diver
      ? const Color(0xFF00D4FF)
      : const Color(0xFFFF8C00);

  String get _typeName => widget.userType == UserType.diver
      ? 'イマジネーション・ダイバー'
      : 'アクション・レーサー';

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 6) return '夜更かし中？';
    if (hour < 12) return 'おはよう！';
    if (hour < 18) return 'こんにちは！';
    return 'おつかれさま！';
  }

  String get _neriMessage {
    if (_tapCount > 5) return 'タップしすぎ！ 笑\nそのエネルギー、瞑想に使おう';
    if (widget.gameState.streakDays >= 7) return '7日連続！すごい！\n脳が確実に変わってきてるよ';
    if (widget.gameState.todaySessions > 0) return '今日もトレーニングお疲れ様！\n明日も一緒に頑張ろう';
    return widget.userType == UserType.diver
        ? '今日は何を観察しようか？\n一緒に深く潜ろう'
        : '今日もブレーキ練習しよう！\n衝動をコントロールだ';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              // ヘッダー（挨拶＋ストリーク）
              _buildGreetingHeader(),
              const SizedBox(height: 20),

              // ネリ（バディ）
              Center(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    setState(() => _tapCount++);
                  },
                  child: NeriWidget(
                    type: widget.userType == UserType.diver
                        ? BuddyType.diver
                        : BuddyType.racer,
                    message: _neriMessage,
                    level: widget.gameState.level.clamp(1, 10),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // クリスタル・ゲージ（水が溜まるクリスタル容器）
              Center(
                child: CrystalGauge(
                  progress: widget.gameState.expProgress,
                  currentExp: widget.gameState.currentExp,
                  maxExp: widget.gameState.maxExp,
                  level: widget.gameState.level,
                  vesselShape: widget.gameState.vesselShape,
                  liquidClarity: widget.gameState.liquidClarity,
                  userType: widget.userType,
                  reps: widget.gameState.totalReps,
                ),
              ),
              const SizedBox(height: 16),

              // タイプ別パラメータバー
              _buildParameterBar(),
              const SizedBox(height: 16),

              // デイリークエスト
              _buildDailyQuest(),
              const SizedBox(height: 16),

              // ショートカットモード
              _buildShortcutMode(),
              const SizedBox(height: 16),

              // 今日のステータス
              _buildTodayStatus(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  /// 挨拶ヘッダー
  Widget _buildGreetingHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _greeting,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _brightAccent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _typeName,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _brightAccent,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        // ストリーク表示
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(AppIcons.streak, color: const Color(0xFFFF6B35), size: 20),
              Text(
                '${widget.gameState.streakDays}日',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: _brightAccent,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// タイプ固有パラメータバー
  Widget _buildParameterBar() {
    final paramValue = widget.gameState.typeParameter / 100.0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                widget.gameState.typeParameterIcon,
                color: _brightAccent,
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                widget.gameState.typeParameterName,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                '${widget.gameState.typeParameter}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: _brightAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Stack(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.locked,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: paramValue,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_brightAccent, _accentColor],
                    ),
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [
                      BoxShadow(
                        color: _brightAccent.withValues(alpha: 0.4),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// デイリークエスト
  Widget _buildDailyQuest() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _brightAccent.withValues(alpha: 0.15),
            AppColors.surface,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _brightAccent.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.quest, color: _brightAccent, size: 20),
              SizedBox(width: 6),
              Text(
                'デイリー・クエスト',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: _brightAccent.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                  child: Icon(
                    widget.gameState.todaySessions > 0
                        ? AppIcons.skillComplete
                        : Icons.gps_fixed_rounded,
                    color: widget.gameState.todaySessions > 0
                        ? const Color(0xFF4CAF50)
                        : _brightAccent,
                    size: 18,
                  ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.gameState.dailyQuestText,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.gameState.todaySessions > 0
                            ? '完了済み！ストリーク維持中'
                            : '達成で +50 EXP',
                        style: TextStyle(
                          fontSize: 11,
                          color: widget.gameState.todaySessions > 0
                              ? const Color(0xFF4CAF50)
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ショートカットモード（30秒緊急クエスト）
  Widget _buildShortcutMode() {
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        // TODO: 30秒セッションへ遷移
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFE91E63).withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFE91E63).withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(AppIcons.emergency, color: const Color(0xFFE91E63), size: 20),
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '緊急クエスト：30秒深呼吸',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'やる気が出ない日でもストリーク維持！',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }

  /// 今日のステータス
  Widget _buildTodayStatus() {
    final minutes = widget.gameState.todayDurationSeconds ~/ 60;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.calendar, color: AppColors.textPrimary, size: 16),
              const SizedBox(width: 4),
              const Text(
                '今日のステータス',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _todayStat(AppIcons.brainEffect, '${widget.gameState.todaySessions}', '回'),
              _todayStat(AppIcons.timer, '$minutes', '分'),
              _todayStat(AppIcons.strength, '${widget.gameState.totalReps}', '総レップ'),
              _todayStat(AppIcons.badge, '${widget.gameState.badges.length}', 'バッジ'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _todayStat(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, size: 20, color: _brightAccent),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: _brightAccent,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
