import 'package:flutter/material.dart';
import 'user_type.dart';
import '../theme/app_icons.dart';

/// ユーザーのゲーム進捗状態
class GameState {
  /// 現在のレベル
  final int level;

  /// 現在のEXP
  final int currentExp;

  /// 次のレベルまでのEXP
  final int maxExp;

  /// ユーザータイプ
  final UserType userType;

  /// タイプ固有パラメータ（0〜100）
  /// ダイバー: 覚醒度、レーサー: ブレーキ力
  final int typeParameter;

  /// 連続日数（ストリーク）
  final int streakDays;

  /// 完了スキルIDリスト
  final List<String> completedSkills;

  /// 現在アクティブなスキルID
  final String? activeSkillId;

  /// 獲得バッジリスト
  final List<String> badges;

  /// 総合Rep数
  final int totalReps;

  /// 今日のセッション回数
  final int todaySessions;

  /// 今日の合計時間（秒）
  final int todayDurationSeconds;

  /// 隠しノードが解放されているか
  final bool hiddenNodeUnlocked;

  const GameState({
    this.level = 1,
    this.currentExp = 0,
    this.maxExp = 200,
    this.userType = UserType.diver,
    this.typeParameter = 10,
    this.streakDays = 0,
    this.completedSkills = const [],
    this.activeSkillId,
    this.badges = const [],
    this.totalReps = 0,
    this.todaySessions = 0,
    this.todayDurationSeconds = 0,
    this.hiddenNodeUnlocked = false,
  });

  /// レベルに応じた必要EXP計算
  static int expForLevel(int level) {
    // Lv1:200, Lv2:350, Lv3:500, Lv4:700, Lv5:1000...
    return (200 + (level - 1) * 150).clamp(200, 2000);
  }

  /// タイプパラメータ名
  String get typeParameterName {
    switch (userType) {
      case UserType.diver:
        return '覚醒度';
      case UserType.racer:
        return 'ブレーキ力';
    }
  }

  /// タイプパラメータのアイコン
  IconData get typeParameterIcon {
    switch (userType) {
      case UserType.diver:
        return AppIcons.awareness;
      case UserType.racer:
        return AppIcons.braking;
    }
  }

  /// 進捗率（0.0〜1.0）
  double get expProgress => maxExp > 0 ? currentExp / maxExp : 0.0;

  /// クリスタルの器の形状レベル（1〜5）
  /// Lv1-2:球体、Lv3-4:星型、Lv5+:ハスの花
  int get vesselShape {
    if (level <= 2) return 1;
    if (level <= 4) return 2;
    return 3;
  }

  /// 器の液体の澄み度（0.0〜1.0）
  /// 連続日数に応じて濁り→澄み切った青に変化
  double get liquidClarity {
    return (streakDays / 30.0).clamp(0.0, 1.0);
  }

  /// EXP追加後の状態を返す
  GameState addExp(int exp) {
    int newExp = currentExp + exp;
    int newLevel = level;
    int newMaxExp = maxExp;

    while (newExp >= newMaxExp) {
      newExp -= newMaxExp;
      newLevel++;
      newMaxExp = expForLevel(newLevel);
    }

    // タイプパラメータもレベルに連動して少しずつ上昇
    final newParam = (typeParameter + (exp / 20).round()).clamp(0, 100);

    return GameState(
      level: newLevel,
      currentExp: newExp,
      maxExp: newMaxExp,
      userType: userType,
      typeParameter: newParam,
      streakDays: streakDays,
      completedSkills: completedSkills,
      activeSkillId: activeSkillId,
      badges: badges,
      totalReps: totalReps,
      todaySessions: todaySessions,
      todayDurationSeconds: todayDurationSeconds,
      hiddenNodeUnlocked: hiddenNodeUnlocked,
    );
  }

  /// セッション完了後の状態を返す
  GameState completeSession({
    required int reps,
    required int durationSeconds,
    int bonusExp = 0,
    String? completedSkillId,
    String? newBadge,
  }) {
    final baseExp = (reps * 5) + (durationSeconds ~/ 10) + bonusExp;
    final newState = addExp(baseExp);

    final newCompletedSkills = [...completedSkills];
    if (completedSkillId != null && !newCompletedSkills.contains(completedSkillId)) {
      newCompletedSkills.add(completedSkillId);
    }

    final newBadges = [...badges];
    if (newBadge != null && !newBadges.contains(newBadge)) {
      newBadges.add(newBadge);
    }

    return GameState(
      level: newState.level,
      currentExp: newState.currentExp,
      maxExp: newState.maxExp,
      userType: userType,
      typeParameter: newState.typeParameter,
      streakDays: streakDays,
      completedSkills: newCompletedSkills,
      activeSkillId: activeSkillId,
      badges: newBadges,
      totalReps: totalReps + reps,
      todaySessions: todaySessions + 1,
      todayDurationSeconds: todayDurationSeconds + durationSeconds,
      hiddenNodeUnlocked: hiddenNodeUnlocked || streakDays >= 7,
    );
  }

  /// デイリークエストのテキストを取得
  String get dailyQuestText {
    if (completedSkills.isEmpty) {
      return userType == UserType.diver
          ? '「スポット・ライト」で10秒間一点を見つめよう'
          : '「ハンド・プレス」で手をギュッと握って脱力しよう';
    }
    // 次の未完了スキルを推奨
    return '次のスキルに挑戦しよう！';
  }

  /// 肯定的フィードバックメッセージ（ランダム）
  static const List<String> positiveMessages = [
    '気が散ったのは脳が元気な証拠です',
    '戻れた瞬間に脳神経が太くなりました',
    '今日も脳のトレーニングができました',
    '雑念に気づけること自体がスゴいことです',
    '小さな一歩が大きな変化を生みます',
    '脳は変わり続けています。あなたの努力のおかげで',
    '今日の積み重ねが、明日の集中力になります',
    '完璧じゃなくていい。やったこと自体が成功です',
  ];
}
