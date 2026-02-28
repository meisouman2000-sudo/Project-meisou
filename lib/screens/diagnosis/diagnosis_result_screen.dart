import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_theme.dart';
import '../../models/user_type.dart';
import '../../widgets/buddy_widget.dart';
import '../main_navigation.dart';

/// 診断結果画面
/// ダイバー or レーサーの判定結果を演出付きで表示
class DiagnosisResultScreen extends StatefulWidget {
  final DiagnosisResult result;

  const DiagnosisResultScreen({super.key, required this.result});

  @override
  State<DiagnosisResultScreen> createState() => _DiagnosisResultScreenState();
}

class _DiagnosisResultScreenState extends State<DiagnosisResultScreen>
    with TickerProviderStateMixin {
  late AnimationController _revealController;
  late Animation<double> _revealAnim;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;

  bool _showDetails = false;

  @override
  void initState() {
    super.initState();

    _revealController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _revealAnim = CurvedAnimation(
      parent: _revealController,
      curve: Curves.easeOutBack,
    );

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnim = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );

    // 演出スタート
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      _revealController.forward();
    });

    Future.delayed(const Duration(milliseconds: 2000), () {
      if (!mounted) return;
      _fadeController.forward();
      setState(() {
        _showDetails = true;
      });
    });
  }

  @override
  void dispose() {
    _revealController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Color get _typeColor {
    return widget.result.type == UserType.diver
        ? const Color(0xFF5FA8D3)
        : const Color(0xFFFFAA5C);
  }

  Color get _typeColorLight {
    return widget.result.type == UserType.diver
        ? const Color(0xFFB8D4E3)
        : const Color(0xFFF5CEB0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                const SizedBox(height: 20),

                // ヘッダー
                const Text(
                  '診断完了',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 32),

                // ネリの登場（タイプに応じたカラー）
                AnimatedBuilder(
                  animation: _revealAnim,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _revealAnim.value,
                      child: Opacity(
                        opacity: _revealAnim.value.clamp(0.0, 1.0),
                        child: NeriWidget(
                          message: widget.result.type == UserType.diver
                              ? '気づいたね？\n君は広い世界を\n旅するダイバーだ'
                              : 'わかったよ！\n君は誰よりも速い\nレーサーなんだね',
                          type: widget.result.type == UserType.diver
                              ? BuddyType.diver
                              : BuddyType.racer,
                          mood: BuddyMood.happy,
                          level: 1,
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 32),

                // タイプ名
                AnimatedBuilder(
                  animation: _revealAnim,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _revealAnim.value.clamp(0.0, 1.0),
                      child: Column(
                        children: [
                          Text(
                            'あなたは…',
                            style: TextStyle(
                              fontSize: 14,
                              color: _typeColor.withValues(alpha: 0.7),
                            ),
                          ),
                          const SizedBox(height: 8),
                          ShaderMask(
                            shaderCallback: (bounds) => LinearGradient(
                              colors: [_typeColorLight, _typeColor],
                            ).createShader(bounds),
                            child: Text(
                              widget.result.typeName,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 32),

                // 詳細情報（フェードイン）
                if (_showDetails)
                  AnimatedBuilder(
                    animation: _fadeAnim,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _fadeAnim.value,
                        child: Column(
                          children: [
                            // タイプ説明
                            _detailCard(
                              Icons.psychology_alt_rounded,
                              'あなたのタイプ',
                              widget.result.typeDescription,
                            ),
                            const SizedBox(height: 16),

                            // 科学的根拠
                            _detailCard(
                              Icons.biotech_rounded,
                              '脳科学的な根拠',
                              widget.result.scientificBasis,
                            ),
                            const SizedBox(height: 16),

                            // テスト結果サマリー
                            _buildScoreCard(),
                            const SizedBox(height: 40),

                            // 冒険開始ボタン
                            Container(
                              width: double.infinity,
                              height: 60,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [_typeColor, _typeColorLight],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: _typeColor.withValues(alpha: 0.4),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                onPressed: () {
                                  HapticFeedback.mediumImpact();
                                  Navigator.of(context).pushAndRemoveUntil(
                                    MaterialPageRoute(
                                      builder: (context) => MainNavigation(
                                        userType: widget.result.type,
                                      ),
                                    ),
                                    (route) => false,
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                                child: const Text(
                                  '冒険を始める！',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailCard(IconData icon, String title, String content) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _typeColor.withValues(alpha: 0.15),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: _typeColor),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _typeColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textPrimary,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _typeColor.withValues(alpha: 0.15),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.show_chart_rounded, size: 16, color: _typeColor),
              const SizedBox(width: 6),
              Text(
                'テスト結果',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _typeColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _scoreItem('正答率', '${widget.result.accuracy.toStringAsFixed(0)}%'),
              _scoreItem('見逃し', '${widget.result.omissionErrors}回'),
              _scoreItem('お手つき', '${widget.result.commissionErrors}回'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _scoreItem(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: _typeColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
