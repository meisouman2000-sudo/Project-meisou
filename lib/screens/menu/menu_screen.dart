import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_icons.dart';

/// メニュー画面 - 「格納庫」
class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(AppIcons.inventory, color: AppColors.textPrimary, size: 26),
                    const SizedBox(width: 8),
                    const Text(
                      '格納庫',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text('コレクション・記録・設定', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                const SizedBox(height: 24),
                _sectionTitle(Icons.auto_stories_rounded, 'ライブラリ（図鑑）'),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: _menuCard(Icons.menu_book_rounded, 'コラム', '脳の攻略本', AppColors.primary, badge: '3/8')),
                  const SizedBox(width: 12),
                  Expanded(child: _menuCard(AppIcons.badge, 'バッジ', '称号コレクション', AppColors.gold, badge: '5/20')),
                ]),
                const SizedBox(height: 24),
                _sectionTitle(AppIcons.growthChart, 'レポート'),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: _menuCard(Icons.calendar_month_rounded, 'カレンダー', 'スタンプ記録', AppColors.secondary)),
                  const SizedBox(width: 12),
                  Expanded(child: _menuCard(Icons.insights_rounded, 'グラフ', 'Rep数の推移', AppColors.accent)),
                ]),
                const SizedBox(height: 24),
                _sectionTitle(Icons.settings_rounded, '設定'),
                const SizedBox(height: 12),
                _settingsCard(),
                const SizedBox(height: 24),
                _profileCard(),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textPrimary, size: 20),
        const SizedBox(width: 6),
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
      ],
    );
  }

  Widget _menuCard(IconData icon, String title, String subtitle, Color color, {String? badge}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.1), blurRadius: 15, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          if (badge != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
              child: Text(badge, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color)),
            ),
        ]),
        const SizedBox(height: 12),
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ]),
    );
  }

  Widget _settingsCard() {
    final items = [
      (Icons.music_note_rounded, 'BGM設定', '環境音の調整', AppColors.primary),
      (Icons.record_voice_over_rounded, 'ガイド音声', '音声の種類・音量', AppColors.accent),
      (Icons.vibration_rounded, 'バイブレーション', '強 / 弱 / OFF', AppColors.secondary),
      (Icons.notifications_rounded, '通知設定', 'リマインダー', AppColors.gold),
    ];
    return Container(
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: items.asMap().entries.map((e) {
          final i = e.key;
          final item = e.value;
          return Column(children: [
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              leading: Container(
                width: 40, height: 40,
                decoration: BoxDecoration(color: item.$4.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
                child: Icon(item.$1, color: item.$4, size: 22),
              ),
              title: Text(item.$2, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              subtitle: Text(item.$3, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            ),
            if (i < items.length - 1) Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Divider(height: 1, color: AppColors.surfaceLight.withValues(alpha: 0.5))),
          ]);
        }).toList(),
      ),
    );
  }

  Widget _profileCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.primary.withValues(alpha: 0.2))),
      child: Row(children: [
        Container(
          width: 50, height: 50,
          decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppColors.primaryGradient),
          child: Center(child: Icon(AppIcons.brainEffect, color: Colors.white, size: 26)),
        ),
        const SizedBox(width: 16),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('マインドバディ冒険者', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          SizedBox(height: 4),
          Text('ダイバータイプ（不注意優勢型）', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ])),
        const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
      ]),
    );
  }
}
