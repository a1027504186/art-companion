import 'package:flutter_test/flutter_test.dart';
import 'package:art_companion/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ArtCompanionApp());
    expect(find.byType(ArtCompanionApp), findsOneWidget);
  });
}
