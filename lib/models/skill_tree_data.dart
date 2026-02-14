import 'package:flutter/material.dart';
import 'user_type.dart';
import '../theme/app_icons.dart';

/// スキルノードの定義
class SkillNodeData {
  final String id;
  final String name;
  final IconData icon;
  final String description;
  final String guidance;      // セッション中のガイダンス
  final String brainEffect;   // 脳への効果
  final int durationMinutes;
  final int level;            // 1, 2, 3
  final int order;            // レベル内の順番(0-4)
  final List<String> prerequisites; // 前提スキルID
  final bool isHidden;        // 隠しノードか
  final String? hiddenCondition;    // 隠しノードの出現条件テキスト
  final int expReward;        // 獲得EXP
  final String? badge;        // 獲得バッジ名（nullなら無し）

  const SkillNodeData({
    required this.id,
    required this.name,
    required this.icon,
    required this.description,
    required this.guidance,
    required this.brainEffect,
    required this.durationMinutes,
    required this.level,
    required this.order,
    this.prerequisites = const [],
    this.isHidden = false,
    this.hiddenCondition,
    this.expReward = 50,
    this.badge,
  });
}

/// 統合スキルツリー（ダイバー・レーサー共通）
/// 注意力(Focus)と抑制力(Brake)をバランスよく鍛える
class UnifiedSkillTree {
  static const List<SkillNodeData> nodes = [
    // ===== Lv.1：覚醒と活力（Awakening & Vitality）=====
    SkillNodeData(
      id: 'unified_1_1',
      name: 'スポット・ライト',
      icon: AppIcons.spotlight,
      description: '10秒間、一点だけを見つめる',
      guidance: '画面の中心にある光だけを\nじっと見つめてみよう\n\n10秒間、瞬きしてもいいよ\nでも視線はそらさないで',
      brainEffect: '最も基本的な注意固定。視覚野→前頭前野の接続を強化',
      durationMinutes: 1,
      level: 1,
      order: 0,
      expReward: 30,
    ),
    SkillNodeData(
      id: 'unified_1_2',
      name: 'ハンド・プレス',
      icon: AppIcons.handPress,
      description: '手だけを全力で握り、脱力',
      guidance: '手をギュッと\n全力で握って！\n\n5秒…4…3…2…1…\n\nパッと開いて！\nジーンとする感覚を味わおう',
      brainEffect: '局所的な筋収縮→弛緩で身体感覚への意識を開始',
      durationMinutes: 1,
      level: 1,
      order: 1,
      prerequisites: ['unified_1_1'],
      expReward: 40,
    ),
    SkillNodeData(
      id: 'unified_1_3',
      name: '小さな足音',
      icon: AppIcons.smallSound,
      description: '部屋の微細な環境音を1つ見つける',
      guidance: '目を開けたまま\n耳を澄まそう\n\n一番小さな音は何？\n時計？冷蔵庫？呼吸？',
      brainEffect: '聴覚注意でDMNを遮断。聴覚野→前頭前野のルートを開通',
      durationMinutes: 2,
      level: 1,
      order: 2,
      prerequisites: ['unified_1_2'],
      expReward: 40,
    ),
    SkillNodeData(
      id: 'unified_1_4',
      name: '指先のドラマー',
      icon: AppIcons.drummer,
      description: '一定リズムで膝を叩く',
      guidance: 'トントントン…\n\n一定のリズムで\n膝を叩いてみよう\n\n指が触れる瞬間の\n感覚だけに集中',
      brainEffect: 'リズム運動によるセロトニン分泌促進。落ち着きを創出',
      durationMinutes: 2,
      level: 1,
      order: 3,
      prerequisites: ['unified_1_3'],
      expReward: 50,
    ),
    SkillNodeData(
      id: 'unified_1_5',
      name: 'ハイ・フォーカス',
      icon: AppIcons.highFocus,
      description: '音と光の両方に意識を向ける',
      guidance: '視覚と聴覚を\n同時に使おう\n\n光を見つめながら\n音にも耳を澄ませて',
      brainEffect: 'マルチモーダル注意の統合。覚醒レベルを最大化',
      durationMinutes: 3,
      level: 1,
      order: 4,
      prerequisites: ['unified_1_4'],
      expReward: 80,
      badge: '覚醒の達人',
    ),

    // ===== Lv.2：観察と制御（Observation & Control）=====
    SkillNodeData(
      id: 'unified_2_1',
      name: '思考の付箋',
      icon: AppIcons.thoughtNote,
      description: '「あ、考えた」と気づく練習',
      guidance: '座って目を閉じよう\n\n何か考えが浮かんだら\n「あ、考えた」と心の中でつぶやく\nそれだけでOK',
      brainEffect: 'メタ認知の基礎。前頭前野背外側の活性化を開始',
      durationMinutes: 3,
      level: 2,
      order: 0,
      prerequisites: ['unified_1_5'],
      expReward: 50,
    ),
    SkillNodeData(
      id: 'unified_2_2',
      name: '30秒フリーズ',
      icon: AppIcons.freeze,
      description: '石像のように固まる',
      guidance: 'よし、フリーズ！\n\n30秒間\n石像になろう\n\n指一本動かさない\n呼吸だけが動いている',
      brainEffect: '運動抑制の基礎訓練。補足運動野のブレーキ回路を起動',
      durationMinutes: 3,
      level: 2,
      order: 1,
      prerequisites: ['unified_2_1'],
      expReward: 60,
    ),
    SkillNodeData(
      id: 'unified_2_3',
      name: 'ドローン・ビュー',
      icon: AppIcons.droneView,
      description: '自分の思考を天井から眺めるイメージ',
      guidance: '天井から自分を\n見下ろしてみよう\n\n考えている自分を\n上から眺める感覚で',
      brainEffect: '脱同一化（脱フュージョン）。観察する自己を育成',
      durationMinutes: 4,
      level: 2,
      order: 2,
      prerequisites: ['unified_2_2'],
      expReward: 60,
    ),
    SkillNodeData(
      id: 'unified_2_4',
      name: 'スルー・スキル',
      icon: AppIcons.throughSkill,
      description: '鼻が痒くても5秒待ってみる',
      guidance: '体がムズムズしても\nすぐに動かない\n\n5秒だけ待ってみよう\n\n痒い→掻きたい→…待つ\nその衝動を観察して',
      brainEffect: '衝動への遅延反応訓練。前頭前野の抑制ゲートを強化',
      durationMinutes: 4,
      level: 2,
      order: 3,
      prerequisites: ['unified_2_3'],
      expReward: 60,
    ),
    SkillNodeData(
      id: 'unified_2_5',
      name: '思考の交通整理',
      icon: AppIcons.trafficLight,
      description: '雑念を右から左へ受け流す',
      guidance: '雑念が来ても\n止めなくていい\n\n雲が流れるように\n右から来て、左へ流す\nただ眺めるだけ',
      brainEffect: '非反応性の獲得。前帯状皮質の成熟',
      durationMinutes: 5,
      level: 2,
      order: 4,
      prerequisites: ['unified_2_4'],
      expReward: 100,
      badge: '制御の司令塔',
    ),

    // ===== Lv.3：静寂と波乗り（Silence & Surfing）=====
    SkillNodeData(
      id: 'unified_3_1',
      name: 'カウント1-10',
      icon: AppIcons.count10,
      description: '一巡するまで集中を繋ぐ',
      guidance: '1から10まで\n呼吸を数えてみよう\n\n途中で雑念が来たら\n1に戻る\n\n何回10に到達できる？',
      brainEffect: '持続的注意の本格トレーニング。前頭前野の筋肥大',
      durationMinutes: 5,
      level: 3,
      order: 0,
      prerequisites: ['unified_2_5'],
      expReward: 70,
    ),
    SkillNodeData(
      id: 'unified_3_2',
      name: '波乗り（小）',
      icon: AppIcons.surfSmall,
      description: '小さな衝動を観察して消えるのを待つ',
      guidance: '小さな「やりたい！」が来たら\n\nそれは小波だよ\n①来たね\n②高まってきた\n③…消えていく\n\nただ乗っていよう',
      brainEffect: 'アージサーフィンの基礎。小さな衝動への耐性獲得',
      durationMinutes: 5,
      level: 3,
      order: 1,
      prerequisites: ['unified_3_1'],
      expReward: 80,
    ),
    SkillNodeData(
      id: 'unified_3_3',
      name: 'リターン・プロ',
      icon: AppIcons.returnPro,
      description: '雑念から戻る速度を競う',
      guidance: '気が散ったことに\n気づいた瞬間！\n\nすぐに呼吸に戻ろう\n戻る速度が大事\n\n気づいた＝成功だよ',
      brainEffect: '注意の復帰速度を最適化。前頭前野-ACC間の高速通信路を構築',
      durationMinutes: 5,
      level: 3,
      order: 2,
      prerequisites: ['unified_3_2'],
      expReward: 80,
    ),
    SkillNodeData(
      id: 'unified_3_4',
      name: 'ブレーキ・ブレス',
      icon: AppIcons.brakeBreath,
      description: '衝動が来た瞬間に深い呼吸を1回',
      guidance: '衝動が来たその瞬間\n\n深く…深く…\n一回だけ呼吸\n\nその一呼吸が\n最強のブレーキになる',
      brainEffect: '呼吸を抑制のトリガーに条件づけ。迷走神経→副交感系を即時起動',
      durationMinutes: 7,
      level: 3,
      order: 3,
      prerequisites: ['unified_3_3'],
      expReward: 100,
    ),
    SkillNodeData(
      id: 'unified_3_5',
      name: 'マインド・マスター',
      icon: AppIcons.masterDiver,
      description: '目を開けたまま10分間維持',
      guidance: '目を開けたまま\n10分間、ただ在る\n\n思考が来ても\n体が動きたがっても\n\n君はもう大丈夫\n全てを見届けよう',
      brainEffect: '覚醒×集中×抑制の究極統合。実生活への般化',
      durationMinutes: 10,
      level: 3,
      order: 4,
      prerequisites: ['unified_3_4'],
      expReward: 200,
      badge: 'マインド・マスター',
    ),
  ];

  /// 隠しノード
  static const SkillNodeData hiddenNode = SkillNodeData(
    id: 'unified_hidden_1',
    name: 'チート瞑想',
    icon: AppIcons.secret,
    description: '超短縮30秒の特別メソッド',
    guidance: '30秒だけ\n全力で集中しよう\n\nたった30秒\nでも全力の30秒は\n10分に匹敵する',
    brainEffect: '超高密度の集中で、短時間でも前頭前野を刺激',
    durationMinutes: 1,
    level: 1,
    order: 5,
    isHidden: true,
    hiddenCondition: '7日間連続で瞑想を達成',
    expReward: 100,
  );
}

/// スキルツリー全体のヘルパー
class SkillTreeHelper {
  /// タイプに関わらず統合スキル一覧を取得
  static List<SkillNodeData> getSkills(UserType type) {
    return UnifiedSkillTree.nodes;
  }

  /// 統合隠しノードを取得
  static SkillNodeData getHiddenNode(UserType type) {
    return UnifiedSkillTree.hiddenNode;
  }

  /// レベル別のスキルを取得
  static List<SkillNodeData> getSkillsByLevel(UserType type, int level) {
    return getSkills(type).where((s) => s.level == level).toList();
  }

  /// レベル名を取得（統合版）
  static String getLevelName(UserType type, int level) {
    switch (level) {
      case 1: return '覚醒と活力';
      case 2: return '観察と制御';
      case 3: return '静寂と波乗り';
      default: return '';
    }
  }

  /// レベルの期間を取得
  static String getLevelPeriod(int level) {
    switch (level) {
      case 1: return '1ヶ月目（1-3分）';
      case 2: return '2-3ヶ月目（3-5分）';
      case 3: return '3ヶ月以降（5分以上）';
      default: return '';
    }
  }
}
