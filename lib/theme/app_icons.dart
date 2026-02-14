import 'package:flutter/material.dart';

/// アプリ全体で使用する洗練されたアイコンマッピング
/// 絵文字の代わりにMaterial Iconsを統一的なスタイルで使用
class AppIcons {
  AppIcons._();

  // ===== スキルアイコン（ダイバー） =====
  static const IconData spotlight = Icons.flashlight_on_rounded;        // スポット・ライト
  static const IconData movingEye = Icons.visibility_rounded;           // ムービング・アイ
  static const IconData smallSound = Icons.hearing_rounded;             // 小さな足音
  static const IconData orchestra = Icons.music_note_rounded;           // オーケストラ
  static const IconData highFocus = Icons.bolt_rounded;                 // ハイ・フォーカス
  static const IconData thoughtNote = Icons.sticky_note_2_rounded;      // 思考の付箋
  static const IconData sorter = Icons.label_rounded;                   // 仕分け人
  static const IconData droneView = Icons.flight_rounded;               // ドローン・ビュー
  static const IconData heartbeat = Icons.favorite_rounded;             // 内臓のささやき
  static const IconData trafficLight = Icons.traffic_rounded;           // 思考の交通整理
  static const IconData count3 = Icons.looks_3_rounded;                 // カウント1-3
  static const IconData count10 = Icons.looks_rounded;                  // カウント1-10
  static const IconData returnPro = Icons.replay_rounded;               // リターン・プロ
  static const IconData deepDive = Icons.waves_rounded;                 // 静寂のダイブ
  static const IconData masterDiver = Icons.emoji_events_rounded;       // マスター・ダイバー

  // ===== スキルアイコン（レーサー） =====
  static const IconData handPress = Icons.front_hand_rounded;           // ハンド・プレス
  static const IconData fullBodyRelease = Icons.fitness_center_rounded; // フルボディ・リリース
  static const IconData afterglow = Icons.auto_awesome_rounded;         // ジーンとする余韻
  static const IconData drummer = Icons.touch_app_rounded;              // 指先のドラマー
  static const IconData heartTracker = Icons.monitor_heart_rounded;     // 心拍トラッカー
  static const IconData freeze = Icons.ac_unit_rounded;                 // 30秒フリーズ
  static const IconData throughSkill = Icons.shield_rounded;            // スルー・スキル
  static const IconData soundGuard = Icons.volume_off_rounded;          // サウンド・ガード
  static const IconData goStop = Icons.swap_horiz_rounded;              // Go/Stopスイッチ
  static const IconData slowMotion = Icons.slow_motion_video_rounded;   // スローモーション
  static const IconData waveSign = Icons.water_rounded;                 // 波の予兆
  static const IconData surfSmall = Icons.surfing_rounded;              // 波乗り（小）
  static const IconData surfBig = Icons.tsunami_rounded;                // 波乗り（大）
  static const IconData brakeBreath = Icons.air_rounded;                // ブレーキ・ブレス
  static const IconData silentRacer = Icons.emoji_events_rounded;       // 静寂のレーサー

  // ===== 共通アイコン =====
  static const IconData secret = Icons.auto_awesome_rounded;            // シークレット
  static const IconData locked = Icons.lock_outline_rounded;            // ロック
  static const IconData streak = Icons.local_fire_department_rounded;   // ストリーク
  static const IconData quest = Icons.explore_rounded;                  // クエスト
  static const IconData emergency = Icons.emergency_rounded;            // 緊急クエスト
  static const IconData timer = Icons.timer_rounded;                    // タイマー
  static const IconData exp = Icons.diamond_rounded;                    // EXP
  static const IconData brain = Icons.psychology_rounded;               // 脳
  static const IconData rep = Icons.redo_rounded;                       // レップ
  static const IconData badge = Icons.military_tech_rounded;            // バッジ
  static const IconData calendar = Icons.calendar_today_rounded;        // カレンダー
  static const IconData chart = Icons.analytics_rounded;                // チャート
  static const IconData brainEffect = Icons.psychology_alt_rounded;     // 脳への効果
  static const IconData skillComplete = Icons.check_circle_rounded;     // スキル完了
  static const IconData levelUp = Icons.upgrade_rounded;                // レベルアップ
  static const IconData branch = Icons.call_split_rounded;              // 分岐
  static const IconData relax = Icons.spa_rounded;                      // リラックス
  static const IconData focus = Icons.center_focus_strong_rounded;      // 集中
  static const IconData luckyDrop = Icons.casino_rounded;               // ラッキー・ドロップ
  static const IconData growthChart = Icons.show_chart_rounded;         // 成長グラフ
  static const IconData strength = Icons.fitness_center_rounded;        // 筋力（レップ数）
  static const IconData awareness = Icons.lightbulb_rounded;            // 覚醒度
  static const IconData braking = Icons.do_not_disturb_on_rounded;      // ブレーキ力
  static const IconData inventory = Icons.inventory_2_rounded;          // 格納庫

  // ===== 器の形状アイコン =====
  static const IconData vesselSphere = Icons.blur_circular_rounded;     // 球体
  static const IconData vesselStar = Icons.star_rounded;                // 星型
  static const IconData vesselLotus = Icons.local_florist_rounded;      // ハスの花

  // ===== バッジアイコン =====
  static const IconData badgeDiver = Icons.scuba_diving_rounded;        // 覚醒のダイバー
  static const IconData badgeGuide = Icons.explore_rounded;             // 迷宮の案内人
  static const IconData badgeObserver = Icons.emoji_events_rounded;     // 深海の観測者
  static const IconData badgeRacer = Icons.speed_rounded;               // エネルギーの操縦士
  static const IconData badgeMaster = Icons.front_hand_rounded;         // 静止の達人
  static const IconData badgeStorm = Icons.emoji_events_rounded;        // 嵐を制する者

  // ===== ナビゲーション =====
  static const IconData home = Icons.home_rounded;
  static const IconData skills = Icons.account_tree_rounded;
  static const IconData menu = Icons.grid_view_rounded;

  /// スキルIDからアイコンを取得
  static IconData getSkillIcon(String skillId) {
    return _skillIconMap[skillId] ?? Icons.circle_rounded;
  }

  static const Map<String, IconData> _skillIconMap = {
    // ダイバー
    'diver_1_1': spotlight,
    'diver_1_2': movingEye,
    'diver_1_3': smallSound,
    'diver_1_4': orchestra,
    'diver_1_5': highFocus,
    'diver_2_1': thoughtNote,
    'diver_2_2': sorter,
    'diver_2_3': droneView,
    'diver_2_4': heartbeat,
    'diver_2_5': trafficLight,
    'diver_3_1': count3,
    'diver_3_2': count10,
    'diver_3_3': returnPro,
    'diver_3_4': deepDive,
    'diver_3_5': masterDiver,
    'diver_hidden_1': secret,
    // レーサー
    'racer_1_1': handPress,
    'racer_1_2': fullBodyRelease,
    'racer_1_3': afterglow,
    'racer_1_4': drummer,
    'racer_1_5': heartTracker,
    'racer_2_1': freeze,
    'racer_2_2': throughSkill,
    'racer_2_3': soundGuard,
    'racer_2_4': goStop,
    'racer_2_5': slowMotion,
    'racer_3_1': waveSign,
    'racer_3_2': surfSmall,
    'racer_3_3': surfBig,
    'racer_3_4': brakeBreath,
    'racer_3_5': silentRacer,
    'racer_hidden_1': secret,
  };
}

/// スキルノード用のアイコンウィジェット
/// グラデーション＋グロー付きの洗練されたアイコン表示
class SkillIconWidget extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color color;
  final bool isGlowing;

  const SkillIconWidget({
    super.key,
    required this.icon,
    this.size = 24,
    this.color = Colors.white,
    this.isGlowing = false,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          color,
          color.withValues(alpha: 0.7),
        ],
      ).createShader(bounds),
      child: Icon(
        icon,
        size: size,
        color: Colors.white,
      ),
    );
  }
}

/// UI装飾用のアイコンウィジェット（アクセントカラー付き）
class AccentIconWidget extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color? color;
  final Color? backgroundColor;

  const AccentIconWidget({
    super.key,
    required this.icon,
    this.size = 20,
    this.color,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? const Color(0xFF00D4FF);
    return Container(
      width: size + 12,
      height: size + 12,
      decoration: BoxDecoration(
        color: (backgroundColor ?? iconColor).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        icon,
        size: size,
        color: iconColor,
      ),
    );
  }
}
