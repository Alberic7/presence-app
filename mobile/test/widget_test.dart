
import 'package:flutter_test/flutter_test.dart';
import 'package:presence_app/main.dart';
void main() {
  testWidgets('L application PresenceApp se lance', (WidgetTester tester) async {
    await tester.pumpWidget(const PresenceApp());

    expect(find.text('Bienvenue !'), findsOneWidget);
  });
}
