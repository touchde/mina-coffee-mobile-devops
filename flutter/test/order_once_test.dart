// A slow network: the order takes a second to arrive, and an impatient customer taps again.
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:mina_coffee/api.dart';
import 'package:mina_coffee/main.dart';
import 'package:mina_coffee/token_store.dart';

import 'fake_server.dart';

void main() {
  testWidgets('two quick taps on Order place one order', (tester) async {
    final server = fakeServer();
    var orders = 0;
    // The fake server, but each order takes one second and is counted.
    final slowServer = MockClient((request) async {
      if (request.body.contains('placeOrder')) {
        orders++;
        await Future<void>.delayed(const Duration(seconds: 1));
      }
      return server.post(
        request.url,
        headers: request.headers,
        body: request.body,
      );
    });
    await tester.pumpWidget(
      MinaCoffeeApp(
        api: MinaApi(client: slowServer),
        tokenStore: MemoryTokenStore(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Latte'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Order 1'));
    await tester.pump(
      const Duration(milliseconds: 300),
    ); // the first order is on its way
    await tester.tap(find.text('Order 1'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(orders, 1);
  });
}
