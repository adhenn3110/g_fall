import 'package:flutter_test/flutter_test.dart';
import 'package:g_fall/main.dart';

void main() {
  testWidgets('G-Fall app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const GFallApp());

    expect(find.text('G-Fall'), findsOneWidget);
  });
}