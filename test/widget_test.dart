import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ghost_runner_app/main.dart';

void main() {
  testWidgets('App should launch without errors', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: GhostRunnerApp()));

    // Verify that the app loads
    expect(find.text('Ghost Runner'), findsOneWidget);
  });
}
