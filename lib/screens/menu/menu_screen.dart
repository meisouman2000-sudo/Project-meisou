import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_icons.dart';
import '../../theme/theme_mode_scope.dart';
import '../splash/splash_screen.dart';

/// メニュー画面 - 「格納庫」
class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final scope = ThemeModeScope.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                // スプラッシュ再表示（最上部に配置して確実に表示）
                _buildSplashReplayCard(context, colorScheme),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Icon(AppIcons.inventory, color: colorScheme.onSurface, size: 26),
                    const SizedBox(width: 8),
                    Text(
                      '格納庫',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: colorScheme.onSurface),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('コレクション・記録・設定', style: TextStyle(fontSize: 14, color: colorScheme.onSurfaceVariant)),
                const SizedBox(height: 24),
                if (scope != null) _buildThemeSwitch(context, scope, colorScheme),
                const SizedBox(height: 24),
                _sectionTitle(context, Icons.auto_stories_rounded, 'ライブラリ（図鑑）'),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: _menuCard(context, Icons.menu_book_rounded, 'コラム', '脳の攻略本', AppColors.primary, badge: '3/8')),
                  const SizedBox(width: 12),
                  Expanded(child: _menuCard(context, AppIcons.badge, 'バッジ', '称号コレクション', AppColors.gold, badge: '5/20')),
                ]),
                const SizedBox(height: 24),
                _sectionTitle(context, AppIcons.growthChart, 'レポート'),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: _menuCard(context, Icons.calendar_month_rounded, 'カレンダー', 'スタンプ記録', AppColors.secondary)),
                  const SizedBox(width: 12),
                  Expanded(child: _menuCard(context, Icons.insights_rounded, 'グラフ', 'Rep数の推移', AppColors.accent)),
                ]),
                const SizedBox(height: 24),
                _sectionTitle(context, Icons.settings_rounded, '設定'),
                const SizedBox(height: 12),
                _settingsCard(context),
                const SizedBox(height: 24),
                _profileCard(context),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSplashReplayCard(BuildContext context, ColorScheme colorScheme) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SplashScreen(standalone: true)),
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.play_circle_outline_rounded, color: AppColors.accent, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('スプラッシュを再表示', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: colorScheme.onSurface)),
                    const SizedBox(height: 4),
                    Text('起動アニメーションを確認', style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThemeSwitch(BuildContext context, ThemeModeScope scope, ColorScheme colorScheme) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.brightness_6_rounded, color: colorScheme.primary, size: 22),
              const SizedBox(width: 8),
              Text('表示', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colorScheme.onSurface)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _themeChip(
                  context,
                  label: 'ライト',
                  icon: Icons.light_mode_rounded,
                  isSelected: !isDark,
                  onTap: () => scope.setThemeMode(ThemeMode.light),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _themeChip(
                  context,
                  label: 'ダーク',
                  icon: Icons.dark_mode_rounded,
                  isSelected: isDark,
                  onTap: () => scope.setThemeMode(ThemeMode.dark),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _themeChip(BuildContext context, {required String label, required IconData icon, required bool isSelected, required VoidCallback onTap}) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? colorScheme.primary.withValues(alpha: 0.15) : colorScheme.surface,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(
              color: isSelected ? colorScheme.primary : colorScheme.outline.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, IconData icon, String title) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, color: colorScheme.onSurface, size: 20),
        const SizedBox(width: 6),
        Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colorScheme.onSurface)),
      ],
    );
  }

  Widget _menuCard(BuildContext context, IconData icon, String title, String subtitle, Color color, {String? badge}) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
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
        Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: colorScheme.onSurface)),
        const SizedBox(height: 4),
        Text(subtitle, style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant)),
      ]),
    );
  }

  Widget _settingsCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final items = [
      (Icons.music_note_rounded, 'BGM設定', '環境音の調整', AppColors.primary),
      (Icons.record_voice_over_rounded, 'ガイド音声', '音声の種類・音量', AppColors.accent),
      (Icons.vibration_rounded, 'バイブレーション', '強 / 弱 / OFF', AppColors.secondary),
      (Icons.notifications_rounded, '通知設定', 'リマインダー', AppColors.gold),
    ];
    return Container(
      decoration: BoxDecoration(color: colorScheme.surface, borderRadius: BorderRadius.circular(20)),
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
              title: Text(item.$2, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: colorScheme.onSurface)),
              subtitle: Text(item.$3, style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant)),
              trailing: Icon(Icons.chevron_right_rounded, color: colorScheme.onSurfaceVariant),
            ),
            if (i < items.length - 1) Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Divider(height: 1, color: colorScheme.outline.withValues(alpha: 0.3))),
          ]);
        }).toList(),
      ),
    );
  }

  Widget _profileCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.2)),
      ),
      child: Row(children: [
        Container(
          width: 50, height: 50,
          decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppColors.primaryGradient),
          child: const Center(child: Icon(AppIcons.brainEffect, color: Colors.white, size: 26)),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('マインドバディ冒険者', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: colorScheme.onSurface)),
            const SizedBox(height: 4),
            Text('ダイバータイプ（不注意優勢型）', style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant)),
          ]),
        ),
        Icon(Icons.chevron_right_rounded, color: colorScheme.onSurfaceVariant),
      ]),
    );
  }
}
