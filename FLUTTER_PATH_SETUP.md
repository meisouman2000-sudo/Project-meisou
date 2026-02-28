# Flutter を PATH に追加する（Windows）

Flutter は **C:\flutter** にインストールされています。次のどちらかで使えるようにできます。

---

## 方法1: 今のターミナルだけで使う（すぐ試す用）

**PowerShell** で、プロジェクトフォルダにいる状態で：

```powershell
$env:Path += ";C:\flutter\bin"
flutter --version
```

これでこのターミナルを開いている間だけ `flutter` が使えます。  
アプリのプレビューは：

```powershell
cd "c:\Users\negis\Downloads\Project-meisou-main\Project-meisou-main"
$env:Path += ";C:\flutter\bin"
flutter run -d chrome
```

---

## 方法2: 永続的に PATH に追加する（おすすめ）

1. **Windows の「環境変数」を開く**
   - スタートメニューで「環境変数」と検索 → **「システム環境変数の編集」** を開く  
   または  
   - **Win + R** → `sysdm.cpl`  Enter → **「詳細設定」** → **「環境変数」**

2. **Path を編集**
   - **ユーザー環境変数** の一覧で **Path** を選ぶ → **「編集」**
   - **「新規」** → 次を入力して OK：
     ```
     C:\flutter\bin
     ```
   - すべてのウィンドウで **OK** で閉じる。

3. **Cursor をやり直す**
   - Cursor を**完全に終了**してから、もう一度 Cursor を起動する。
   - 新しいターミナルで `flutter --version` を実行して、バージョンが表示されれば OK。

---

## うまくいかないとき

- **「C:\flutter\bin に flutter.bat があるか」を確認**
  - エクスプローラーで `C:\flutter\bin` を開き、`flutter.bat` があるか見てください。
- **別の場所にインストールした場合**
  - 実際に Flutter を入れたフォルダの **bin**（例: `D:\tools\flutter\bin`）を、上と同じ手順で PATH に追加してください。
