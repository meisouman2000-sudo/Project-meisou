import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_icons.dart';
import '../../models/user_type.dart';
import '../../models/skill_tree_data.dart';
import '../../models/game_state.dart';
import '../../widgets/skill_node.dart';
import '../../services/haptic_patterns.dart';

/// スキル画面 - 「脳内コネクト・マップ」
/// タイプ別の詳細スキルツリーで長期的成長を可視化
class SkillsScreen extends StatelessWidget {
  final UserType userType;
  final GameState gameState;

  const SkillsScreen({
    super.key,
    this.userType = UserType.diver,
    this.gameState = const GameState(),
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              _buildProgressOverview(),
              const SizedBox(height: 24),
              // Lv.1
              _buildLevelSection(context, 1),
              const SizedBox(height: 16),
              // Lv.2
              _buildLevelSection(context, 2),
              const SizedBox(height: 16),
              // Lv.3
              _buildLevelSection(context, 3),
              const SizedBox(height: 16),
              // 隠しノード
              _buildHiddenSection(context),
              const SizedBox(height: 24),
              // 分岐ルート選択
              _buildBranchSection(context),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  /// ヘッダー
  Widget _buildHeader() {
    final courseName = userType == UserType.diver
        ? 'イマジネーション・ダイバー'
        : 'アクション・レーサー';
    final courseIcon = userType == UserType.diver
        ? AppIcons.deepDive
        : AppIcons.badgeRacer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(courseIcon, color: userType == UserType.diver
                ? const Color(0xFF00D4FF) : const Color(0xFFFF8C00), size: 28),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                '脳内コネクト・マップ',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'コース：$courseName',
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  /// 進捗概要カード
  Widget _buildProgressOverview() {
    final totalSkills = SkillTreeHelper.getSkills(userType).length;
    final completedCount = gameState.completedSkills
        .where((id) => SkillTreeHelper.getSkills(userType).any((s) => s.id == id))
        .length;
    final progressPercent = totalSkills > 0
        ? (completedCount / totalSkills * 100).round()
        : 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.surfaceLight,
            AppColors.surface,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primaryLight.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          // 進捗リング
          SizedBox(
            width: 60,
            height: 60,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 60,
                  height: 60,
                  child: CircularProgressIndicator(
                    value: completedCount / totalSkills.clamp(1, 100),
                    strokeWidth: 5,
                    backgroundColor: AppColors.locked,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      userType == UserType.diver
                          ? const Color(0xFF00D4FF)
                          : const Color(0xFFFF8C00),
                    ),
                  ),
                ),
                Text(
                  '$progressPercent%',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // 統計
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '習得スキル $completedCount / $totalSkills',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _miniStat(AppIcons.badge, '${gameState.badges.length} バッジ'),
                    const SizedBox(width: 12),
                    _miniStat(AppIcons.streak, '${gameState.streakDays} 日連続'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStat(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(
          fontSize: 12, color: AppColors.textSecondary,
        )),
      ],
    );
  }

  /// レベルセクション（Lv.1/2/3）
  Widget _buildLevelSection(BuildContext context, int level) {
    final skills = SkillTreeHelper.getSkillsByLevel(userType, level);
    final levelName = SkillTreeHelper.getLevelName(userType, level);
    final period = SkillTreeHelper.getLevelPeriod(level);

    // レベルが解放されているか
    final isUnlocked = level == 1 ||
        skills.first.prerequisites.every(
            (p) => gameState.completedSkills.contains(p));

    final levelColor = userType == UserType.diver
        ? [const Color(0xFF00D4FF), const Color(0xFF6EC1E4), const Color(0xFF1A73E8)]
        : [const Color(0xFFFF8C00), const Color(0xFFE4A06E), const Color(0xFFFF5722)];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnlocked
              ? levelColor[level - 1].withValues(alpha: 0.3)
              : AppColors.locked.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // セクションヘッダー
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isUnlocked
                      ? levelColor[level - 1].withValues(alpha: 0.2)
                      : AppColors.locked.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Lv.$level',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isUnlocked
                        ? levelColor[level - 1]
                        : AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      levelName,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isUnlocked
                            ? AppColors.textPrimary
                            : AppColors.textMuted,
                      ),
                    ),
                    Text(
                      period,
                      style: TextStyle(
                        fontSize: 11,
                        color: isUnlocked
                            ? AppColors.textSecondary
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isUnlocked)
                const Icon(Icons.lock, color: AppColors.textMuted, size: 20),
            ],
          ),
          const SizedBox(height: 16),

          // スキルノード行
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: skills.asMap().entries.map((entry) {
                final i = entry.key;
                final skill = entry.value;
                final state = _getNodeState(skill);

                return Row(
                  children: [
                    SkillNodeWidget(
                      title: skill.name,
                      icon: skill.icon,
                      state: state,
                      level: level,
                      isKeySkill: skill.order == 4,
                      badge: skill.badge,
                      masteryCount: 0, // TODO: 永続化後に実データを
                      onTap: () => _showSkillDetail(context, skill, state),
                    ),
                    if (i < skills.length - 1)
                      _buildConnector(
                        isLocked: !isUnlocked || !gameState.completedSkills.contains(skill.id),
                        isCompleted: gameState.completedSkills.contains(skill.id),
                      ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  /// ノードの状態を判定
  SkillNodeState _getNodeState(SkillNodeData skill) {
    if (gameState.completedSkills.contains(skill.id)) {
      return SkillNodeState.completed;
    }
    if (skill.prerequisites.isEmpty ||
        skill.prerequisites.every((p) => gameState.completedSkills.contains(p))) {
      return SkillNodeState.available;
    }
    return SkillNodeState.locked;
  }

  /// ノード間の接続線
  Widget _buildConnector({bool isLocked = false, bool isCompleted = false}) {
    return Container(
      width: 24,
      height: 2,
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isCompleted
              ? [AppColors.gold, AppColors.gold.withValues(alpha: 0.5)]
              : isLocked
                  ? [AppColors.locked, AppColors.locked]
                  : [AppColors.primary, AppColors.primary.withValues(alpha: 0.5)],
        ),
        borderRadius: BorderRadius.circular(1),
        boxShadow: isCompleted
            ? [BoxShadow(
                color: AppColors.gold.withValues(alpha: 0.3),
                blurRadius: 4,
              )]
            : null,
      ),
    );
  }

  /// 隠しノードセクション
  Widget _buildHiddenSection(BuildContext context) {
    final hidden = SkillTreeHelper.getHiddenNode(userType);
    final isUnlocked = gameState.hiddenNodeUnlocked;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnlocked
              ? const Color(0xFF9C27B0).withValues(alpha: 0.3)
              : AppColors.locked.withValues(alpha: 0.2),
          style: BorderStyle.solid,
        ),
      ),
      child: Row(
        children: [
          SkillNodeWidget(
            title: hidden.name,
            icon: hidden.icon,
            state: isUnlocked
                ? (gameState.completedSkills.contains(hidden.id)
                    ? SkillNodeState.completed
                    : SkillNodeState.hiddenUnlocked)
                : SkillNodeState.hidden,
            onTap: isUnlocked
                ? () => _showSkillDetail(context, hidden,
                    gameState.completedSkills.contains(hidden.id)
                        ? SkillNodeState.completed
                        : SkillNodeState.hiddenUnlocked)
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(AppIcons.secret, size: 18,
                        color: isUnlocked ? const Color(0xFF9C27B0) : AppColors.textMuted),
                    const SizedBox(width: 4),
                    Text(
                      isUnlocked ? 'シークレット解放！' : 'シークレットスキル',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isUnlocked
                            ? const Color(0xFF9C27B0)
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  isUnlocked
                      ? hidden.description
                      : '条件：${hidden.hiddenCondition ?? "???"}',
                  style: TextStyle(
                    fontSize: 12,
                    color: isUnlocked
                        ? AppColors.textSecondary
                        : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 分岐ルートセクション
  Widget _buildBranchSection(BuildContext context) {
    // Lv.2完了で分岐が開放される
    final lv2Skills = SkillTreeHelper.getSkillsByLevel(userType, 2);
    final isUnlocked = lv2Skills.every(
        (s) => gameState.completedSkills.contains(s.id));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnlocked
              ? AppColors.secondary.withValues(alpha: 0.3)
              : AppColors.locked.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.branch, size: 22,
                  color: isUnlocked ? AppColors.secondary : AppColors.textMuted),
              const SizedBox(width: 8),
              Text(
                '専門ルート分岐',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isUnlocked
                      ? AppColors.textPrimary
                      : AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            isUnlocked
                ? 'Lv.2 完了おめでとう！次のルートを選ぼう'
                : 'Lv.2 を全てクリアすると解放されます',
            style: TextStyle(
              fontSize: 12,
              color: isUnlocked
                  ? AppColors.textSecondary
                  : AppColors.textMuted,
            ),
          ),
          if (isUnlocked) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildRouteCard(
                    icon: AppIcons.relax,
                    title: 'リラックス特化',
                    description: '副交感神経を優先的に強化',
                    color: const Color(0xFF00BCD4),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildRouteCard(
                    icon: AppIcons.focus,
                    title: '集中力特化',
                    description: '前頭前野の集中回路を強化',
                    color: const Color(0xFFFF9800),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRouteCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 28, color: color),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            description,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// スキル詳細ダイアログ
  void _showSkillDetail(BuildContext context, SkillNodeData skill, SkillNodeState state) {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ハンドル
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppColors.textMuted,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),

            // アイコン＋名前
            Container(
              width: 56, height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (userType == UserType.diver
                    ? const Color(0xFF00D4FF) : const Color(0xFFFF8C00))
                    .withValues(alpha: 0.15),
              ),
              child: Icon(
                skill.icon,
                size: 32,
                color: userType == UserType.diver
                    ? const Color(0xFF00D4FF) : const Color(0xFFFF8C00),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              skill.name,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              skill.description,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),

            // 報酬情報
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _infoChip(AppIcons.timer, '${skill.durationMinutes}分'),
                const SizedBox(width: 12),
                _infoChip(AppIcons.exp, '+${skill.expReward} EXP'),
                if (skill.badge != null) ...[
                  const SizedBox(width: 12),
                  _infoChip(AppIcons.badge, skill.badge!),
                ],
              ],
            ),
            const SizedBox(height: 16),

            // 脳科学的効果
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(AppIcons.brainEffect, size: 14, color: AppColors.textPrimary),
                      const SizedBox(width: 4),
                      const Text(
                        '脳への効果',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    skill.brainEffect,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // アクションボタン
            if (state == SkillNodeState.available ||
                state == SkillNodeState.hiddenUnlocked)
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    HapticPatterns.skillUnlockBasic();
                    Navigator.pop(context);
                    // TODO: セッション画面へ遷移
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: userType == UserType.diver
                        ? const Color(0xFF00D4FF)
                        : const Color(0xFFFF8C00),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'このワークを始める',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

            if (state == SkillNodeState.completed)
              Column(
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, color: AppColors.gold, size: 20),
                      SizedBox(width: 4),
                      Text(
                        '習得済み',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.gold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.textMuted),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'もう一度練習する（熟練度UP）',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
