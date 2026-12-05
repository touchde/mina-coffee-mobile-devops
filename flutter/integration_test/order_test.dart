// The whole app on a real device or emulator, ordering from the real server.
// Start the server first; on the Android emulator, run `adb reverse tcp:4000 tcp:4000` too.
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mina_coffee/api.dart';
import 'package:mina_coffee/main.dart';
import 'package:mina_coffee/token_store.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'a member signs in, orders, then finds the order in the history',
    (tester) async {
      // The real Keystore on the device: start signed out, whatever an earlier run left there.
      final tokenStore = SecureTokenStore();
      await tokenStore.delete();
      await tester.pumpWidget(
        MinaCoffeeApp(
          api: MinaApi(),
          tokenStore: tokenStore,
          locale: const Locale('en'),
        ),
      );
      // Wait for the menu to load.
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(find.text('6000 riel'), findsOneWidget);

      await tester.tap(find.text('Members: sign in for 20% off'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '012345678');
      await tester.enterText(find.byType(TextField).last, '2468');
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      // Wait for the server to sign Dara in.
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(find.text('Dara, member (20% off)'), findsOneWidget);
      expect(await tokenStore.read(), isNotNull); // stored in the Keystore

      await tester.tap(find.text('Latte'));
      await tester.tap(find.text('Latte'));
      await tester.tap(find.text('Croissant'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Order 3'));
      // Wait for the order to be placed.
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // 2 × 5280 + 3520: the server's prices, not the test's.
      final placed = find.textContaining(': 14080 riel');
      expect(placed, findsOneWidget);
      final id = tester.widget<Text>(placed).data!.split(':').first;

      await tester.tap(find.byIcon(Icons.receipt_long));
      // Wait for the history to load.
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(find.text(id), findsOneWidget);
      expect(find.text('3 items'), findsOneWidget);
    },
  );
}
