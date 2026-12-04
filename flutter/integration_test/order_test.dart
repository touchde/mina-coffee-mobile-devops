// The whole app on a real device or emulator, ordering from the real server.
// Start the server first; on the Android emulator, run `adb reverse tcp:4000 tcp:4000` too.
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mina_coffee/api.dart';
import 'package:mina_coffee/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a member orders two lattes and a croissant from the server', (
    tester,
  ) async {
    await tester.pumpWidget(MinaCoffeeApp(api: MinaApi()));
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
    expect(find.textContaining('14080 riel'), findsOneWidget);
  });
}
