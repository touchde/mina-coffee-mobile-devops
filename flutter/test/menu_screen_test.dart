import 'package:flutter_test/flutter_test.dart';
import 'package:mina_coffee/api.dart';
import 'package:mina_coffee/main.dart';

import 'fake_server.dart';

void main() {
  testWidgets('order two lattes and a croissant', (tester) async {
    await tester.pumpWidget(MinaCoffeeApp(api: MinaApi(client: fakeServer())));
    await tester.pumpAndSettle();
    expect(find.text('6000 riel'), findsOneWidget);

    await tester.tap(find.text('Latte'));
    await tester.tap(find.text('Latte'));
    await tester.tap(find.text('Croissant'));
    await tester.pumpAndSettle(); // the order button slides in
    expect(find.text('Order 3'), findsOneWidget);

    await tester.tap(find.text('Order 3'));
    await tester.pumpAndSettle();
    expect(
      find.text('ORD-1001: 14080 riel, ready in 9 minutes'),
      findsOneWidget,
    );
  });

  testWidgets('the About dialog shows the version', (tester) async {
    await tester.pumpWidget(MinaCoffeeApp(api: MinaApi(client: fakeServer())));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('About'));
    await tester.pumpAndSettle();
    expect(find.text('development build'), findsOneWidget);
  });
}
