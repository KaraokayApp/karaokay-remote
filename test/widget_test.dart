import 'package:flutter_test/flutter_test.dart';
import 'package:remote/main.dart';

void main() {
  testWidgets('App renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const KaraokeRemoteApp());
    expect(find.byType(KaraokeRemoteApp), findsOneWidget);
  });
}
