# Mind Buddy (瞑想アプリ - Antigravity)

## 開発の意図・目的
「Mind Buddy」は、ADHD特性（多動性・衝動性・不注意）を持つユーザーを対象とした、**ゲーミフィケーションとエビデンスベースの瞑想を融合させたiOS/Android向けアプリケーション**です。

**コアコンセプト:**
- **バディと共に成長**: AIキャラクター「ネリ」との対話や育成を通じて、継続的なモチベーションを維持する。
- **可視化された進歩**: マインド・レシーバー（クリスタルゲージ）やスキルツリー「脳内コネクト・マップ」により、脳の変化やスキルの習得を視覚的に実感できる。
- **特性に応じたアプローチ**: ユーザーの特性タイプ（ダイバー/レーサー/ミックス）を診断し、最適な瞑想カリキュラム、UIデザイン、フィードバックを提供する。
- **挫折させない仕組み**: 15秒〜3分の短時間セッション、失敗を許容する優しいフィードバック、適切な報酬設計により、ADHDユーザー特有の「継続の難しさ」を克服する。

## 開発環境
- **Flutter**: 3.38.9 (channel stable)
- **Dart**: 3.10.8
- **DevTools**: 2.51.1
- **OS**: macOS (開発拠点), Windows/Android/iOS対応予定

## アプリ起動方法

### 前提条件
- Flutter SDKがインストールされていること
- 適切なIDE（VS Code, Android Studio, IntelliJなど）がセットアップされていること

### 実行手順

1. **依存関係の取得**
   ```bash
   flutter pub get
   ```

2. **アプリの実行（Chromeプレビュー）**
   最も手軽な動作確認方法です。
   ```bash
   flutter run -d chrome
   ```

3. **アプリの実行（Webサーバー）**
   常に **http://localhost:65459** で起動します。ホットリロードを有効にするには **必ず** `flutter run` で起動してください（`flutter build web` 後の静的ファイル配信ではホットリロードは動作しません）。

   **簡単起動:** プロジェクトルートで `run_web.bat` をダブルクリック、またはターミナルで実行：
   ```bash
   # 外側のフォルダにいる場合
   .\run_web.bat

   # またはプロジェクトルート（pubspec.yaml があるフォルダ）で直接
   flutter run -d web-server
   ```
   - **変更の自動反映**: `.vscode/settings.json` で「保存時にホットリロード」を有効にしています。ファイルを保存（Ctrl+S）すると、ブラウザに自動で反映されます。Dart/Flutter 拡張機能が必要です。
   - 反映されない場合はターミナルで `R`（ホットリスタート）か、ブラウザで **Ctrl+Shift+R**（強制再読み込み）を試してください。

4. **アプリの実行（iOSシミュレータ / Androidエミュレータ）**
   モバイルデバイスでの動作を確認する場合。
   ```bash
   # iOS
   open -a Simulator
   flutter run -d ups

   # Android
   # エミュレータを起動してから:
   flutter run -d android
   ```

5. **検証（Lintチェック）**
   コードの品質チェックを行います。
   ```bash
   flutter analyze
   ```

## デザイン方針（UI/UXトレンド）

本アプリのUI/UXは **README2.md** に記載の「現在の主流UI/UXトレンドとベストプラクティス」に沿って設計しています。

- **1画面1アクション**・ミニマルで余白を多めに
- **ダークモード・アダプティブテーマ**（システム設定に追従）
- **ソフトな角丸**・太めで読みやすいタイポグラフィ
- **マイクロインタラクション**（タップフィードバックなど）
- **初回1分で価値体験**（オンボーディングで「すぐ始める」オプション）
- **アクセシビリティ**（タップターゲット最小48dp、テーマ対応）

詳細は `docs/APP_OVERVIEW_FOR_UI_UX_RESEARCH.md` の「5.1 トレンド準拠」を参照。

## ディレクトリ構成
- `lib/main.dart`: エントリーポイント
- `lib/screens/`: 各画面の実装（Home, Usage, Diagnosis等）
- `lib/widgets/`: 再利用可能なウィジェット（Buddy, SkillNode, CrystalGauge等）
- `lib/models/`: データモデル（GameState, UserType, SkillTreeData等）
- `lib/theme/`: テーマ定義（AppColors, AppRadius, AppTheme）、アイコン、カラーパレット
- `lib/services/`: ビジネスロジック、バイブレーション制御等
