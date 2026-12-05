// Golden tests: each screen must look exactly like its saved picture, in English and in Khmer.
// Golden files are made on Linux by the "Update goldens" workflow; on a Mac, run: flutter test -x golden
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mina_coffee/api.dart';
import 'package:mina_coffee/main.dart';
import 'package:mina_coffee/token_store.dart';

import 'fake_server.dart';

/// Shows the app at a phone's size, in [language].
Future<void> showApp(WidgetTester tester, String language) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MinaCoffeeApp(
      api: MinaApi(client: fakeServer()),
      tokenStore: MemoryTokenStore('token-dara'), // Dara is signed in
      locale: Locale(language),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final language in ['en', 'km']) {
    testWidgets(
      'the menu with two lattes in the basket ($language)',
      tags: ['golden'],
      (tester) async {
        await showApp(tester, language);
        await tester.tap(find.text('Latte'));
        await tester.tap(find.text('Latte'));
        await tester.pumpAndSettle();

        await expectLater(
          find.byType(MinaCoffeeApp),
          matchesGoldenFile('goldens/menu_$language.png'),
        );
      },
    );

    testWidgets('the order history ($language)', tags: ['golden'], (
      tester,
    ) async {
      await showApp(tester, language);
      await tester.tap(find.byIcon(Icons.receipt_long));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MinaCoffeeApp),
        matchesGoldenFile('goldens/history_$language.png'),
      );
    });
  }
}
