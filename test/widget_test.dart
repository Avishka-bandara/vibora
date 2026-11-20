import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibora/app/app.dart';

void main() {
  testWidgets('ViboraApp smoke test', (WidgetTester tester) async {
    // Build our app inside ProviderScope
    await tester.pumpWidget(
      const ProviderScope(
        child: ViboraApp(),
      ),
    );

    // Verify app builds cleanly
    expect(find.byType(ViboraApp), findsOneWidget);
  });
}
