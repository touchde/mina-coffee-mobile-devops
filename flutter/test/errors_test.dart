// What the customer sees when the server says no: an error, or no orders at all.
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mina_coffee/api.dart';
import 'package:mina_coffee/main.dart';
import 'package:mina_coffee/token_store.dart';

import 'fake_server.dart';

/// A server that answers every request with a GraphQL error.
MockClient brokenServer(String message) => MockClient(
  (request) async => http.Response('{"errors":[{"message":"$message"}]}', 200),
);

/// The fake server, except that one kind of query fails or returns nothing.
MockClient serverWhere(String query, String answer) {
  final normal = fakeServer();
  return MockClient(
    (request) async => request.body.contains(query)
        ? http.Response(answer, 200)
        : normal.post(
            request.url,
            headers: request.headers,
            body: request.body,
          ),
  );
}

void main() {
  testWidgets('the menu says why it is not available', (tester) async {
    await tester.pumpWidget(
      MinaCoffeeApp(
        api: MinaApi(client: brokenServer('Shop closed')),
        tokenStore: MemoryTokenStore(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Menu not available: Shop closed'), findsOneWidget);
  });

  testWidgets('a failed order says why', (tester) async {
    final server = serverWhere(
      'placeOrder',
      '{"errors":[{"message":"Out of milk"}]}',
    );
    await tester.pumpWidget(
      MinaCoffeeApp(
        api: MinaApi(client: server),
        tokenStore: MemoryTokenStore('token-dara'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Latte'));
    await tester.pumpAndSettle(); // the order button slides in
    await tester.tap(find.text('Order 1'));
    await tester.pumpAndSettle();
    expect(find.text('Could not order: Out of milk'), findsOneWidget);
  });

  testWidgets('the history says why it is not available', (tester) async {
    final server = serverWhere(
      'myOrders',
      '{"errors":[{"message":"Try again later"}]}',
    );
    await tester.pumpWidget(
      MinaCoffeeApp(
        api: MinaApi(client: server),
        tokenStore: MemoryTokenStore('token-dara'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Your orders'));
    await tester.pumpAndSettle();
    expect(find.text('Orders not available: Try again later'), findsOneWidget);
  });

  testWidgets('a new member has no orders yet', (tester) async {
    final server = serverWhere('myOrders', '{"data":{"myOrders":[]}}');
    await tester.pumpWidget(
      MinaCoffeeApp(
        api: MinaApi(client: server),
        tokenStore: MemoryTokenStore('token-dara'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Your orders'));
    await tester.pumpAndSettle();
    expect(find.text('No orders yet'), findsOneWidget);
  });

  testWidgets('the same messages in Khmer', (tester) async {
    await tester.pumpWidget(
      MinaCoffeeApp(
        api: MinaApi(client: brokenServer('Shop closed')),
        tokenStore: MemoryTokenStore(),
        locale: const Locale('km'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('មិនអាចបង្ហាញម៉ឺនុយបានទេ៖ Shop closed'), findsOneWidget);
  });
}
