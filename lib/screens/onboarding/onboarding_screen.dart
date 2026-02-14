import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_icons.dart';
import '../../models/user_type.dart';
import '../diagnosis/signal_catch_screen.dart';
import '../main_navigation.dart';

/// オンボーディング画面
/// 初回起動時にアプリの説明と診断ゲームへの誘導を行う
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_OnboardingPage> _pages = const [
    _OnboardingPage(
      icon: AppIcons.brain,
      title: 'Mind Buddy へようこそ',
      subtitle: '脳のトレーニングを始めよう',
      description: 'ADHDの特性を活かしながら、\n集中力と自己コントロールを\nゲーム感覚で鍛えるアプリです。',
    ),
    _OnboardingPage(
      icon: Icons.gps_fixed_rounded,
      title: 'あなたの脳を知ろう',
      subtitle: '45秒のミニゲームで診断',
      description: 'まずは簡単な反応ゲームで\nあなたの脳の得意・苦手を\n楽しく分析します。',
    ),
    _OnboardingPage(
      icon: AppIcons.exp,
      title: 'バディと一緒に成長',
      subtitle: 'ネリがあなたを応援',
      description: '診断結果に合わせて\nネリと一緒に\nぴったりのトレーニングを始めよう！',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToNext() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      // 診断ゲームへ
      HapticFeedback.mediumImpact();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const SignalCatchScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // スキップボタン
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TextButton(
                  onPressed: () {
                    // 診断をスキップしてデフォルト(ダイバー)でホーム画面へ
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => const MainNavigation(
                          userType: UserType.diver,
                        ),
                      ),
                      (route) => false,
                    );
                  },
                  child: Text(
                    'スキップ',
                    style: TextStyle(
                      color: AppColors.textSecondary.withValues(alpha: 0.6),
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),

            // ページビュー
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // アイコン
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                AppColors.primary.withValues(alpha: 0.15),
                                AppColors.primary.withValues(alpha: 0.03),
                              ],
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              page.icon,
                              size: 52,
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),

                        // タイトル
                        Text(
                          page.title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          page.subtitle,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.accent.withValues(alpha: 0.8),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // 説明
                        Text(
                          page.description,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textSecondary,
                            height: 1.8,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // インジケーター
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_pages.length, (index) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == index ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: _currentPage == index
                        ? AppColors.accent
                        : AppColors.surfaceLight,
                  ),
                );
              }),
            ),
            const SizedBox(height: 32),

            // ボタン
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  gradient: _currentPage == _pages.length - 1
                      ? AppColors.primaryGradient
                      : null,
                  color: _currentPage != _pages.length - 1
                      ? AppColors.surfaceLight
                      : null,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: _currentPage == _pages.length - 1
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 15,
                            offset: const Offset(0, 6),
                          ),
                        ]
                      : null,
                ),
                child: ElevatedButton(
                  onPressed: _goToNext,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    _currentPage == _pages.length - 1
                        ? '診断ゲームを始める！'
                        : '次へ',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _currentPage == _pages.length - 1
                          ? Colors.white
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage {
  final IconData icon;
  final String title;
  final String subtitle;
  final String description;

  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.description,
  });
}
