// Accessibility gates: every tap target is big enough and labelled, and all text is readable.
import 'package:flutter_test/flutter_test.dart';
import 'package:mina_coffee/api.dart';
import 'package:mina_coffee/main.dart';

import 'fake_server.dart';

void main() {
  testWidgets('the menu screen meets the accessibility guidelines', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(MinaCoffeeApp(api: MinaApi(client: fakeServer())));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Latte')); // show the order button too
    await tester.pumpAndSettle();

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    semantics.dispose();
  });
}
