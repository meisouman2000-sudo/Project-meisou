import 'package:flutter_test/flutter_test.dart';
import 'package:mind_buddy/main.dart';

void main() {
  testWidgets('アプリが正常に起動する', (WidgetTester tester) async {
    await tester.pumpWidget(const MindBuddyApp());
    // ホーム画面が表示されていることを確認
    expect(find.text('ホーム'), findsOneWidget);
  });
}
