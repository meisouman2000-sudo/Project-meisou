import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/app_icons.dart';

/// スキルノードの状態
enum SkillNodeState {
  locked,     // 未開放（グレーアウト）
  available,  // 挑戦可能（点滅＋誘導）
  completed,  // 習得済み（ゴールド）
  mastered,   // 熟練（プラチナ、繰り返し完了）
  branch,     // 分岐点
  hidden,     // 隠しノード（条件未達成）
  hiddenUnlocked, // 隠しノード（解放済み）
}

/// スキルノードウィジェット - スキルツリーの各ノード
/// 洗練されたアイコン・熟練度・隠しノード・重要スキル対応
class SkillNodeWidget extends StatefulWidget {
  final String title;
  final IconData icon;
  final SkillNodeState state;
  final VoidCallback? onTap;
  final int level;
  final int masteryCount;   // 繰り返し回数（0→白, 3→銀, 7→金）
  final bool isKeySkill;    // フェーズ最後の重要スキルか
  final String? badge;      // 獲得バッジ

  const SkillNodeWidget({
    super.key,
    required this.title,
    this.icon = Icons.circle_rounded,
    this.state = SkillNodeState.locked,
    this.onTap,
    this.level = 1,
    this.masteryCount = 0,
    this.isKeySkill = false,
    this.badge,
  });

  @override
  State<SkillNodeWidget> createState() => _SkillNodeWidgetState();
}

class _SkillNodeWidgetState extends State<SkillNodeWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // 挑戦可能・隠し解放のノードのみ点滅
    if (widget.state == SkillNodeState.available ||
        widget.state == SkillNodeState.hiddenUnlocked) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  /// 熟練度の色（繰り返し回数で変化）
  Color get _masteryBorderColor {
    if (widget.state != SkillNodeState.completed &&
        widget.state != SkillNodeState.mastered) {
      return Colors.transparent;
    }
    if (widget.masteryCount >= 7) return const Color(0xFFFFD700); // 金
    if (widget.masteryCount >= 3) return const Color(0xFFC0C0C0); // 銀
    return AppColors.gold.withValues(alpha: 0.6);
  }

  Color get _nodeColor {
    switch (widget.state) {
      case SkillNodeState.locked:
        return AppColors.locked;
      case SkillNodeState.available:
        return AppColors.primary;
      case SkillNodeState.completed:
        return AppColors.gold;
      case SkillNodeState.mastered:
        return const Color(0xFFFFD700);
      case SkillNodeState.branch:
        return AppColors.secondary;
      case SkillNodeState.hidden:
        return AppColors.surfaceLight;
      case SkillNodeState.hiddenUnlocked:
        return const Color(0xFF9C27B0);
    }
  }

  Color get _glowColor {
    switch (widget.state) {
      case SkillNodeState.locked:
      case SkillNodeState.hidden:
        return Colors.transparent;
      case SkillNodeState.available:
        return AppColors.primary.withValues(alpha: 0.5);
      case SkillNodeState.completed:
        return AppColors.gold.withValues(alpha: 0.3);
      case SkillNodeState.mastered:
        return const Color(0xFFFFD700).withValues(alpha: 0.5);
      case SkillNodeState.branch:
        return AppColors.secondary.withValues(alpha: 0.4);
      case SkillNodeState.hiddenUnlocked:
        return const Color(0xFF9C27B0).withValues(alpha: 0.5);
    }
  }

  /// アイコンの色（状態に応じて変化）
  Color get _iconColor {
    switch (widget.state) {
      case SkillNodeState.locked:
        return AppColors.textMuted;
      case SkillNodeState.available:
        return Colors.white;
      case SkillNodeState.completed:
        return const Color(0xFF1A1A2E);
      case SkillNodeState.mastered:
        return const Color(0xFF1A1A2E);
      case SkillNodeState.branch:
        return Colors.white;
      case SkillNodeState.hidden:
        return AppColors.textMuted;
      case SkillNodeState.hiddenUnlocked:
        return Colors.white;
    }
  }

  bool get _isTappable =>
      widget.state != SkillNodeState.locked &&
      widget.state != SkillNodeState.hidden;

  @override
  Widget build(BuildContext context) {
    final nodeSize = widget.isKeySkill ? 78.0 : 65.0;
    final iconSize = widget.isKeySkill ? 30.0 : 24.0;

    return GestureDetector(
      onTap: _isTappable ? widget.onTap : null,
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          final scale = (widget.state == SkillNodeState.available ||
                  widget.state == SkillNodeState.hiddenUnlocked)
              ? _pulseAnimation.value
              : 1.0;
          return Transform.scale(scale: scale, child: child);
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ノード本体
            Container(
              width: nodeSize,
              height: nodeSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _nodeColor,
                border: Border.all(
                  color: widget.state == SkillNodeState.mastered
                      ? _masteryBorderColor
                      : widget.state == SkillNodeState.completed
                          ? _masteryBorderColor
                          : _nodeColor.withValues(alpha: 0.5),
                  width: widget.isKeySkill ? 4 : 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _glowColor,
                    blurRadius: widget.isKeySkill ? 25 : 18,
                    spreadRadius: widget.isKeySkill ? 5 : 3,
                  ),
                ],
              ),
              child: Center(
                child: widget.state == SkillNodeState.locked
                    ? Icon(
                        AppIcons.locked,
                        color: AppColors.textMuted,
                        size: iconSize,
                      )
                    : widget.state == SkillNodeState.hidden
                        ? Icon(
                            Icons.help_outline_rounded,
                            color: AppColors.textMuted,
                            size: iconSize + 4,
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Materialアイコンで表示
                              Icon(
                                widget.icon,
                                size: iconSize,
                                color: _iconColor,
                              ),
                              // 熟練度マーク（金/銀/白の★）
                              if (widget.masteryCount > 0 &&
                                  (widget.state == SkillNodeState.completed ||
                                   widget.state == SkillNodeState.mastered))
                                Padding(
                                  padding: const EdgeInsets.only(top: 1),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: List.generate(
                                      (widget.masteryCount / 3).ceil().clamp(1, 3),
                                      (i) => Icon(
                                        Icons.star_rounded,
                                        size: 8,
                                        color: widget.masteryCount >= 7
                                            ? const Color(0xFFFFD700)
                                            : widget.masteryCount >= 3
                                                ? const Color(0xFFC0C0C0)
                                                : Colors.white54,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
              ),
            ),
            const SizedBox(height: 6),

            // スキル名
            SizedBox(
              width: 80,
              child: Text(
                widget.state == SkillNodeState.hidden
                    ? '???'
                    : widget.title,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: widget.state == SkillNodeState.locked ||
                          widget.state == SkillNodeState.hidden
                      ? AppColors.textMuted
                      : AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // NEXT / SECRET 表示
            if (widget.state == SkillNodeState.available ||
                widget.state == SkillNodeState.hiddenUnlocked)
              Container(
                margin: const EdgeInsets.only(top: 3),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: (widget.state == SkillNodeState.hiddenUnlocked
                      ? const Color(0xFF9C27B0)
                      : AppColors.primary)
                      .withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.state == SkillNodeState.hiddenUnlocked)
                      Padding(
                        padding: const EdgeInsets.only(right: 3),
                        child: Icon(
                          AppIcons.secret,
                          size: 8,
                          color: const Color(0xFF9C27B0),
                        ),
                      ),
                    Text(
                      widget.state == SkillNodeState.hiddenUnlocked
                          ? 'SECRET'
                          : 'NEXT',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                        color: widget.state == SkillNodeState.hiddenUnlocked
                            ? const Color(0xFF9C27B0)
                            : AppColors.primaryLight,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),

            // バッジ表示（アイコン＋テキスト）
            if (widget.badge != null &&
                (widget.state == SkillNodeState.completed ||
                 widget.state == SkillNodeState.mastered))
              Container(
                margin: const EdgeInsets.only(top: 3),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      AppIcons.badge,
                      size: 10,
                      color: AppColors.gold,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      widget.badge!,
                      style: const TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w600,
                        color: AppColors.gold,
                      ),
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
