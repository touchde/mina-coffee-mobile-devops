// A golden test: the menu screen must look exactly like the saved picture.
// Golden files are made on Linux by the "Update goldens" workflow; on a Mac, run: flutter test -x golden
import 'package:flutter_test/flutter_test.dart';
import 'package:mina_coffee/api.dart';
import 'package:mina_coffee/main.dart';

import 'fake_server.dart';

void main() {
  testWidgets(
    'the menu screen with two lattes in the basket',
    tags: ['golden'],
    (tester) async {
      await tester.pumpWidget(
        MinaCoffeeApp(api: MinaApi(client: fakeServer())),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Latte'));
      await tester.tap(find.text('Latte'));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MinaCoffeeApp),
        matchesGoldenFile('goldens/menu_two_lattes.png'),
      );
    },
  );
}
