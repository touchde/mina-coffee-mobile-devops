import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mina_coffee/api.dart';
import 'package:mina_coffee/main.dart';
import 'package:mina_coffee/token_store.dart';

import 'fake_server.dart';

/// The app with the fake server and a token store, which may hold a token from an earlier launch.
Widget app(TokenStore tokenStore) => MinaCoffeeApp(
  api: MinaApi(client: fakeServer()),
  tokenStore: tokenStore,
);

/// Taps two lattes and a croissant, then the order button.
Future<void> orderTwoLattesAndACroissant(WidgetTester tester) async {
  await tester.tap(find.text('Latte'));
  await tester.tap(find.text('Latte'));
  await tester.tap(find.text('Croissant'));
  await tester.pumpAndSettle(); // the order button slides in
  expect(find.text('Order 3'), findsOneWidget);
  await tester.tap(find.text('Order 3'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a guest pays the full price', (tester) async {
    await tester.pumpWidget(app(MemoryTokenStore()));
    await tester.pumpAndSettle();
    expect(find.text('6000 riel'), findsOneWidget);
    expect(
      find.byTooltip('Your orders'),
      findsNothing,
    ); // guests have no history

    await orderTwoLattesAndACroissant(tester);
    expect(find.text('ORD-1001: 17600 riel, ready in 9 min'), findsOneWidget);
  });

  testWidgets('a member signs in and gets 20% off', (tester) async {
    final store = MemoryTokenStore();
    await tester.pumpWidget(app(store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Members: sign in for 20% off'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '012345678');
    await tester.enterText(find.byType(TextField).last, '2468');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Dara, member (20% off)'), findsOneWidget);
    expect(await store.read(), 'token-dara'); // kept for the next launch
    await orderTwoLattesAndACroissant(tester);
    expect(find.text('ORD-1001: 14080 riel, ready in 9 min'), findsOneWidget);
  });

  testWidgets('a wrong PIN says why', (tester) async {
    await tester.pumpWidget(app(MemoryTokenStore()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Members: sign in for 20% off'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '012345678');
    await tester.enterText(find.byType(TextField).last, '1111');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not sign in: Wrong phone number or PIN'),
      findsOneWidget,
    );
  });

  testWidgets('a stored token signs the member in at launch', (tester) async {
    await tester.pumpWidget(app(MemoryTokenStore('token-dara')));
    await tester.pumpAndSettle();
    expect(find.text('Dara, member (20% off)'), findsOneWidget);
  });

  testWidgets('a token the server refuses is deleted', (tester) async {
    final store = MemoryTokenStore('token-from-an-old-secret');
    await tester.pumpWidget(app(store));
    await tester.pumpAndSettle();
    expect(find.text('Members: sign in for 20% off'), findsOneWidget);
    expect(await store.read(), isNull);
  });

  testWidgets('signing out deletes the token', (tester) async {
    final store = MemoryTokenStore('token-dara');
    await tester.pumpWidget(app(store));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Members: sign in for 20% off'), findsOneWidget);
    expect(await store.read(), isNull);
  });

  testWidgets('the About dialog shows the app and server versions', (
    tester,
  ) async {
    await tester.pumpWidget(app(MemoryTokenStore()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('About'));
    await tester.pumpAndSettle();
    expect(find.text('Mina Coffee'), findsWidgets);
    expect(
      find.text('App: development build\nServer: 1.5.0'),
      findsOneWidget,
    ); // no --dart-define in tests
  });
}
