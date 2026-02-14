import 'user_type.dart';

/// カリキュラムのフェーズ
enum CurriculumPhase {
  /// 初期（1ヶ月目、1-3分）
  initial,
  /// 中期（2-3ヶ月目、3-5分）
  intermediate,
  /// 長期（3ヶ月以降、5分以上）
  advanced,
}

/// 瞑想メソッドの種類
enum MeditationMethod {
  // ダイバー向け
  visualAnchor,     // 視覚的アンカー（一点凝視/サウンドハント）
  labeling,         // ラベリング（思考の仕分け）
  breathCounting,   // ブレスカウント（呼吸のカウント）

  // レーサー向け
  muscleRelease,    // 漸進的筋弛緩（ギュッとして、パッ）
  goNoGoMeditation, // Go/No-Go瞑想（フリーズゲーム）
  urgeSurfing,      // アージサーフィン（衝動の波乗り）
}

/// カリキュラムの1ステップ（ワーク）
class CurriculumStep {
  final String title;
  final String description;
  final MeditationMethod method;
  final CurriculumPhase phase;
  final int durationMinutes;
  final String guidanceText;  // セッション中のガイダンス
  final String brainEffect;   // 脳への作用

  const CurriculumStep({
    required this.title,
    required this.description,
    required this.method,
    required this.phase,
    required this.durationMinutes,
    required this.guidanceText,
    required this.brainEffect,
  });
}

/// カリキュラムデータ
class CurriculumData {
  /// ダイバー向けカリキュラムA：「覚醒と維持」
  static const List<CurriculumStep> diverCurriculum = [
    // 初期：覚醒フォーカス
    CurriculumStep(
      title: '一点凝視ワーク',
      description: '目を開けたまま、画面のゆっくり動く図形をじっと見つめる',
      method: MeditationMethod.visualAnchor,
      phase: CurriculumPhase.initial,
      durationMinutes: 2,
      guidanceText: '画面の中心にある光を\nじっと見つめてみよう\n\n目を開けたまま、\nその光だけに集中して',
      brainEffect: 'DMNの強制遮断：視覚情報を処理させ、\n「今」に意識を向けます',
    ),
    CurriculumStep(
      title: 'サウンド・ハント',
      description: '目を閉じず、最も小さな音を探して聞き耳を立てる',
      method: MeditationMethod.visualAnchor,
      phase: CurriculumPhase.initial,
      durationMinutes: 3,
      guidanceText: '目を閉じずに、\n部屋の中の音に耳を澄まそう\n\n時計の針、冷蔵庫の音…\n一番小さな音は何？',
      brainEffect: '聴覚処理で覚醒を維持し、\nマインドワンダリングを防ぎます',
    ),

    // 中期：ラベリング
    CurriculumStep(
      title: '思考の仕分けワーク',
      description: '雑念が湧いたら「考え」「記憶」「音」とラベルをつける',
      method: MeditationMethod.labeling,
      phase: CurriculumPhase.intermediate,
      durationMinutes: 4,
      guidanceText: '雑念が浮かんだら、\nスタンプを押すように名前をつけよう\n\n「考え」「記憶」「音」「体の感覚」\nリズムよく仕分けていこう',
      brainEffect: 'タスクで覚醒を維持し、\nメタ認知力（気づく力）を鍛えます',
    ),

    // 長期：ブレスカウント
    CurriculumStep(
      title: '呼吸のカウント',
      description: '呼吸に意識を戻し、1から10まで数える',
      method: MeditationMethod.breathCounting,
      phase: CurriculumPhase.advanced,
      durationMinutes: 5,
      guidanceText: '吸って、吐いて、1\n吸って、吐いて、2\n\n10まで数えよう\n途中で考え事をしたら1に戻ろう',
      brainEffect: '最も単調な対象で注意を維持する\n高負荷トレーニング。集中持続力に転移します',
    ),
  ];

  /// レーサー向けカリキュラムB：「ブレーキと受容」
  static const List<CurriculumStep> racerCurriculum = [
    // 初期：エネルギーリリース
    CurriculumStep(
      title: 'ギュッとして、パッ',
      description: '全身に力を入れて脱力し、血流の感覚を観察する',
      method: MeditationMethod.muscleRelease,
      phase: CurriculumPhase.initial,
      durationMinutes: 2,
      guidanceText: '全身にギュッと力を入れて…\n5秒キープ\n\nパッと脱力！\nジーンとする感覚を感じてみよう',
      brainEffect: '身体的焦燥感を意図的に発散し、\nセロトニン分泌で脳を落ち着かせます',
    ),
    CurriculumStep(
      title: 'リズム・タッピング',
      description: '指先で一定リズムを刻み、接触の感覚に集中する',
      method: MeditationMethod.muscleRelease,
      phase: CurriculumPhase.initial,
      durationMinutes: 3,
      guidanceText: '指先でトントンと\n一定のリズムを刻もう\n\n指が触れる感覚だけに\n意識を集中して',
      brainEffect: 'リズム運動でセロトニンを促し、\n身体感覚をアンカーにします',
    ),

    // 中期：ブレーキトレーニング
    CurriculumStep(
      title: 'フリーズゲーム',
      description: '合図で完全静止し、呼吸3回まで動かない',
      method: MeditationMethod.goNoGoMeditation,
      phase: CurriculumPhase.intermediate,
      durationMinutes: 4,
      guidanceText: '自由に体を揺らしてOK\n\nでも「ストップ！」の合図で\n完全に止まろう\n\n呼吸3回するまでキープ！',
      brainEffect: '「動く」⇔「止まる」の切替で、\n脳のブレーキ回路を強化します',
    ),

    // 長期：衝動の波乗り
    CurriculumStep(
      title: '衝動の波乗り',
      description: '衝動を「波」としてイメージし、やり過ごす',
      method: MeditationMethod.urgeSurfing,
      phase: CurriculumPhase.advanced,
      durationMinutes: 5,
      guidanceText: '「動きたい」「見たい」\nそんな衝動が来たら…\n\nそれは「波」だよ\n①来た ②高まった ③消えていく\nただ乗っていよう',
      brainEffect: '衝動と戦わず観察してやり過ごす技術。\n自己調整力を劇的に高めます',
    ),
  ];

  /// タイプに応じたカリキュラムを取得
  static List<CurriculumStep> getCurriculum(UserType type) {
    switch (type) {
      case UserType.diver:
        return diverCurriculum;
      case UserType.racer:
        return racerCurriculum;
    }
  }

  /// タイプに応じたカリキュラム名を取得
  static String getCurriculumName(UserType type) {
    switch (type) {
      case UserType.diver:
        return '覚醒と維持コース';
      case UserType.racer:
        return 'ブレーキと受容コース';
    }
  }
}
