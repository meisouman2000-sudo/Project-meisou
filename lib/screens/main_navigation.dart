import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../models/user_type.dart';
import '../models/game_state.dart';
import 'home/home_screen.dart';
import 'skills/skills_screen.dart';
import 'subscription/subscription_screen.dart';
import 'menu/menu_screen.dart';

/// メインナビゲーション
/// ボトムナビゲーションで4つのタブ（ホーム/スキル/プレミアム会員/メニュー）を切替え
class MainNavigation extends StatefulWidget {
  final UserType? userType;

  const MainNavigation({super.key, this.userType});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  late final List<Widget> _screens;
  late final UserType _userType;
  late final GameState _gameState;

  @override
  void initState() {
    super.initState();
    _userType = widget.userType ?? UserType.diver;
    _gameState = GameState(userType: _userType);
    _screens = [
      HomeScreen(userType: _userType, gameState: _gameState),
      SkillsScreen(userType: _userType, gameState: _gameState),
      const SubscriptionScreen(showBackButton: false),
      const MenuScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(context, 0, Icons.home_rounded, 'ホーム'),
                _buildNavItem(context, 1, Icons.account_tree_rounded, 'スキル'),
                _buildNavItem(context, 2, Icons.workspace_premium_rounded, 'プレミアム会員'),
                _buildNavItem(context, 3, Icons.grid_view_rounded, 'メニュー'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _currentIndex = index);
        },
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(
            minHeight: kMinTouchTarget,
            minWidth: kMinTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.accent : theme.colorScheme.onSurface.withValues(alpha: 0.6),
                size: 24,
              ),
              if (isSelected) ...[
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: AppColors.accent,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
