/// ユーザーのADHDタイプ
enum UserType {
  /// ダイバー（不注意優勢型）: 見逃しが多い
  /// 「イマジネーション・ダイバー」
  diver,

  /// レーサー（多動・衝動優勢型）: お手つきが多い
  /// 「アクション・レーサー」
  racer,
}

/// 診断結果データ
class DiagnosisResult {
  /// 見逃し数（Go刺激にタップしなかった回数）
  final int omissionErrors;

  /// お手つき数（No-Go刺激にタップした回数）
  final int commissionErrors;

  /// 正解Goタップ数
  final int correctGo;

  /// 正解NoGo見送り数
  final int correctNoGo;

  /// 総試行数
  final int totalTrials;

  /// ゲーム所要時間（秒）
  final int durationSeconds;

  const DiagnosisResult({
    required this.omissionErrors,
    required this.commissionErrors,
    required this.correctGo,
    required this.correctNoGo,
    required this.totalTrials,
    this.durationSeconds = 45,
  });

  /// 判定結果
  /// omissionErrors > commissionErrors → ダイバー（不注意優勢型）
  /// omissionErrors ≤ commissionErrors → レーサー（衝動優勢型）
  UserType get type {
    if (omissionErrors > commissionErrors) {
      return UserType.diver;
    }
    return UserType.racer;
  }

  /// タイプ名（日本語）
  String get typeName {
    switch (type) {
      case UserType.diver:
        return 'イマジネーション・ダイバー';
      case UserType.racer:
        return 'アクション・レーサー';
    }
  }

  /// タイプの説明
  String get typeDescription {
    switch (type) {
      case UserType.diver:
        return '没頭しすぎて現実を見逃しがちなタイプ。\n脳の覚醒レベルを維持する「覚醒と維持」コースで、\n注意力をトレーニングしていこう。';
      case UserType.racer:
        return '反応は早いがブレーキが苦手なタイプ。\n衝動をコントロールする「ブレーキと受容」コースで、\n自分の反応を乗りこなす技術を学ぼう。';
    }
  }

  /// タイプの脳科学的根拠
  String get scientificBasis {
    switch (type) {
      case UserType.diver:
        return 'ターゲットへの反応漏れは、脳の覚醒レベル低下や\n注意維持の困難（マインドワンダリング）を示唆します。';
      case UserType.racer:
        return '禁止刺激への過剰反応は、前頭前野の抑制機能が\n行動より遅れていることを示唆します。';
    }
  }

  /// 正答率（%）
  double get accuracy {
    if (totalTrials == 0) return 0;
    return (correctGo + correctNoGo) / totalTrials * 100;
  }
}
