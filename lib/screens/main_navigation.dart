import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/user_type.dart';
import '../models/game_state.dart';
import 'home/home_screen.dart';
import 'skills/skills_screen.dart';
import 'menu/menu_screen.dart';

/// メインナビゲーション
/// ボトムナビゲーションで3つのタブ（ホーム/スキル/メニュー）を切替え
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
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.home_rounded, 'ホーム'),
                _buildNavItem(1, Icons.account_tree_rounded, 'スキル'),
                _buildNavItem(2, Icons.grid_view_rounded, 'メニュー'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.accent : AppColors.textSecondary,
              size: 22,
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.accent,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
