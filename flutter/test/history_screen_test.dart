import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mina_coffee/api.dart';
import 'package:mina_coffee/main.dart';
import 'package:mina_coffee/token_store.dart';

import 'fake_server.dart';

void main() {
  testWidgets('the history lists past orders, newest first', (tester) async {
    await tester.pumpWidget(
      MinaCoffeeApp(
        api: MinaApi(client: fakeServer()),
        tokenStore: MemoryTokenStore('token-dara'), // Dara is signed in
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Your orders'));
    await tester.pumpAndSettle();

    expect(find.text('Your orders'), findsOneWidget);
    final ids = tester
        .widgetList<ListTile>(find.byType(ListTile))
        .map((tile) => (tile.title! as Text).data);
    expect(ids, ['ORD-1002', 'ORD-1001']);
    expect(find.text('1 item'), findsOneWidget);
    expect(find.text('3 items'), findsOneWidget);
    expect(find.text('14080 riel'), findsOneWidget);
  });
}
