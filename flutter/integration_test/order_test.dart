// The whole app on a real device or emulator, ordering from the real server.
// Start the server first; on the Android emulator, run `adb reverse tcp:4000 tcp:4000` too.
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mina_coffee/api.dart';
import 'package:mina_coffee/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a member orders, then finds the order in the history', (
    tester,
  ) async {
    await tester.pumpWidget(
      MinaCoffeeApp(api: MinaApi(), locale: const Locale('en')),
    );
    await tester.pumpAndSettle(const Duration(seconds: 1)); // the menu loads
    expect(find.text('6000 riel'), findsOneWidget);

    await tester.tap(find.text('Member (20% off)'));
    await tester.tap(find.text('Latte'));
    await tester.tap(find.text('Latte'));
    await tester.tap(find.text('Croissant'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Order 3'));
    await tester.pumpAndSettle(
      const Duration(seconds: 1),
    ); // the order is placed

    // 2 × 5280 + 3520: the server's prices, not the test's.
    final placed = find.textContaining(': 14080 riel');
    expect(placed, findsOneWidget);
    final id = tester.widget<Text>(placed).data!.split(':').first;

    await tester.tap(find.byIcon(Icons.receipt_long));
    await tester.pumpAndSettle(const Duration(seconds: 1)); // the history loads
    expect(find.text(id), findsOneWidget);
    expect(find.text('3 items'), findsOneWidget);
  });
}
