import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mind_buddy/main.dart';

void main() {
  testWidgets('アプリが正常に起動する', (WidgetTester tester) async {
    await tester.pumpWidget(const MindBuddyApp(initialThemeMode: ThemeMode.dark));
    await tester.pump();
    // スプラッシュ画面に「Mind Buddy」が表示されていることを確認
    expect(find.text('Mind Buddy'), findsOneWidget);
    // スプラッシュのタイマーを進めてテストを完了
    await tester.pump(const Duration(seconds: 6));
  });
}
