import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_icons.dart';

/// サブスクリプション誘導画面
/// プレミアムプランの価値と料金を表示し、申し込みへ誘導する
class SubscriptionScreen extends StatefulWidget {
  /// ボトムタブで表示する場合は false（戻るボタンを非表示）
  final bool showBackButton;

  const SubscriptionScreen({super.key, this.showBackButton = true});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  bool _selectedYearly = true;

  static const List<({IconData icon, String title, String subtitle})> _benefits = [
    (icon: AppIcons.brainEffect, title: '全スキル解放', subtitle: '脳内コネクト・マップの全ノードが使い放題'),
    (icon: AppIcons.exp, title: '限定コンテンツ', subtitle: 'プレミアム専用の瞑想コース・ガイド'),
    (icon: AppIcons.streak, title: 'ストリーク保護', subtitle: '1回だけストリークを復活できるチケット'),
    (icon: Icons.insights_rounded, title: '詳細レポート', subtitle: '週次・月次の成長分析レポート'),
    (icon: AppIcons.badge, title: '限定バッジ', subtitle: 'プレミアム会員だけの特別な称号'),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  if (widget.showBackButton)
                    IconButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).pop();
                      },
                      icon: Icon(Icons.arrow_back_ios_new_rounded, color: cs.onSurface, size: 22),
                    )
                  else
                    const SizedBox(width: 48),
                  Expanded(
                    child: Text(
                      'プレミアム',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),

                    // ヒーローエリア（グラデーション＋キャッチ）
                    _buildHeroSection(context),
                    const SizedBox(height: 28),

                    // 特典リスト
                    Text(
                      'プレミアムでできること',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._benefits.map((b) => _benefitRow(context, b.icon, b.title, b.subtitle)),
                    const SizedBox(height: 24),

                    // プラン選択
                    Text(
                      'プランを選ぶ',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildPlanSelector(context),
                    const SizedBox(height: 24),

                    // CTAボタン
                    _buildCtaButton(context),
                    const SizedBox(height: 16),

                    // 復元・規約リンク
                    _buildFooterLinks(context),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.25),
            AppColors.accent.withValues(alpha: 0.15),
            cs.surface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(AppIcons.exp, color: AppColors.gold, size: 48),
          ),
          const SizedBox(height: 16),
          Text(
            'ネリと、もっと深く。',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'プレミアムで全コンテンツを解放して\n脳のトレーニングを続けよう',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: cs.onSurfaceVariant.withValues(alpha: 0.95),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _benefitRow(BuildContext context, IconData icon, String title, String subtitle) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppColors.accent, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanSelector(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: _planCard(
            context: context,
            cs: cs,
            title: '月額',
            price: '¥680',
            period: '/月',
            isSelected: !_selectedYearly,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _selectedYearly = false);
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _planCard(
            context: context,
            cs: cs,
            title: '年額',
            price: '¥4,800',
            period: '/年',
            badge: 'お得',
            isSelected: _selectedYearly,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _selectedYearly = true);
            },
          ),
        ),
      ],
    );
  }

  Widget _planCard({
    required BuildContext context,
    required ColorScheme cs,
    required String title,
    required String price,
    required String period,
    String? badge,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.2) : cs.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : cs.surface,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (badge != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
              ),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                color: isSelected ? cs.onSurface : cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  price,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? AppColors.accent : cs.onSurface,
                  ),
                ),
                Text(
                  period,
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCtaButton(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          HapticFeedback.mediumImpact();
          // TODO: 実際の課金処理（in_app_purchase 等）に接続
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('課金処理は未接続です。'),
              backgroundColor: cs.surface,
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: cs.onSurface,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Colors.white, Color(0xFFE0E0FF)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ).createShader(bounds),
          child: const Text(
            'プレミアムを始める',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooterLinks(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextButton(
          onPressed: () {
            // TODO: 購入復元
          },
          child: Text('購入を復元', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
        ),
        Text('・', style: TextStyle(color: cs.onSurfaceVariant)),
        TextButton(
          onPressed: () {
            // TODO: 利用規約・プライバシーポリシー
          },
          child: Text('利用規約', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
        ),
      ],
    );
  }
}
