import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mina_coffee/api.dart';
import 'package:mina_coffee/basket_store.dart';
import 'package:mina_coffee/main.dart';
import 'package:mina_coffee/token_store.dart';

import 'fake_server.dart';

void main() {
  test('the saved format is read back', () {
    expect(decodeBasket('{"format":1,"lines":{"latte":2}}'), {'latte': 2});
    expect(decodeBasket(null), isEmpty); // nothing saved yet
    expect(
      decodeBasket('{"format":2,"items":[]}'),
      isEmpty,
    ); // from a newer version
    expect(decodeBasket('not json'), isEmpty);
  });

  testWidgets('the basket is there after the app is opened again', (
    tester,
  ) async {
    final store = MemoryBasketStore();
    await tester.pumpWidget(
      MinaCoffeeApp(
        api: MinaApi(client: fakeServer()),
        tokenStore: MemoryTokenStore(),
        basketStore: store,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Latte'));
    await tester.tap(find.text('Latte'));
    await tester.pumpAndSettle();
    expect(store.saved, {'latte': 2});

    // A new launch with the same store.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      MinaCoffeeApp(
        api: MinaApi(client: fakeServer()),
        tokenStore: MemoryTokenStore(),
        basketStore: store,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Order 2'), findsOneWidget);
  });

  testWidgets('with the flag off, the saved basket is deleted', (tester) async {
    final store = MemoryBasketStore({'latte': 2});
    await tester.pumpWidget(
      MinaCoffeeApp(
        api: MinaApi(client: fakeServer(savedBasket: false)),
        tokenStore: MemoryTokenStore(),
        basketStore: store,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Order 2'), findsNothing);
    expect(store.saved, isEmpty);
  });
}
