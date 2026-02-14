import 'package:flutter/services.dart';

/// 場面別バイブレーションパターン
/// ADHDユーザーの「今ここ」への意識をアンカーする触覚フィードバック
class HapticPatterns {
  /// セッション開始：「トントン」2回軽く叩く
  /// 脳への合図：「今から集中モードに入る」
  static Future<void> sessionStart() async {
    await HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 150));
    await HapticFeedback.lightImpact();
  }

  /// 呼吸ガイド（吸う）：やや強めの振動
  /// リズムを物理的に体に覚えさせる
  static Future<void> breathInhale() async {
    await HapticFeedback.mediumImpact();
  }

  /// 呼吸ガイド（吐く）：軽い振動
  static Future<void> breathExhale() async {
    await HapticFeedback.lightImpact();
  }

  /// 雑念に気づいた時：「プルッ」短く鋭い
  /// 意識が逸れたことを優しく通知
  static Future<void> mindWander() async {
    await HapticFeedback.selectionClick();
  }

  /// レップ完了（+1）：「ポーン」軽く跳ねる
  /// 「戻せた！」成功体験を触覚で強調
  static Future<void> repComplete() async {
    await HapticFeedback.mediumImpact();
  }

  /// 残り1分：「トーン…トーン…」心拍リズム
  /// ラストスパートの集中を促す
  static Future<void> oneMinuteRemaining() async {
    await HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(milliseconds: 800));
    await HapticFeedback.heavyImpact();
  }

  /// セッション終了：「ブーーーン！」力強く長い
  /// 副交感神経へ切替
  static Future<void> sessionComplete() async {
    await HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(milliseconds: 100));
    await HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(milliseconds: 100));
    await HapticFeedback.heavyImpact();
  }

  /// レベルアップ：「タ・タン！」ダブルタップ
  /// 脳に「成功」を刻み込む
  static Future<void> levelUp() async {
    await HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(milliseconds: 200));
    await HapticFeedback.heavyImpact();
  }

  /// スキル解放（白ノード）：軽い振動
  static Future<void> skillUnlockBasic() async {
    await HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 100));
    await HapticFeedback.lightImpact();
  }

  /// スキル解放（金ノード/重要スキル）：大きな振動
  static Future<void> skillUnlockGold() async {
    await HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(milliseconds: 150));
    await HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(milliseconds: 150));
    await HapticFeedback.heavyImpact();
  }

  /// バッジ獲得：特別な振動パターン
  static Future<void> badgeEarned() async {
    await HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 100));
    await HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 100));
    await HapticFeedback.heavyImpact();
  }

  /// ラッキー・ドロップ発生：サプライズ振動
  /// 予測不能な報酬でドーパミンを刺激
  static Future<void> luckyDrop() async {
    await HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 80));
    await HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 80));
    await HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 80));
    await HapticFeedback.heavyImpact();
  }

  /// ステップ完了時の「昇華」：ズーン…と長く重い
  static Future<void> phaseComplete() async {
    await HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(milliseconds: 300));
    await HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(milliseconds: 300));
    await HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(milliseconds: 300));
    await HapticFeedback.heavyImpact();
  }
}
