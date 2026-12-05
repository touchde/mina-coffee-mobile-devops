// Accessibility gates: every tap target is big enough and labelled, and all text is readable.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mina_coffee/api.dart';
import 'package:mina_coffee/main.dart';

import 'fake_server.dart';

/// Checks the four guidelines on whatever is on the screen now.
Future<void> meetsAllGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

void main() {
  for (final language in ['en', 'km']) {
    testWidgets('the menu and the history meet the guidelines ($language)', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        MinaCoffeeApp(
          api: MinaApi(client: fakeServer()),
          locale: Locale(language),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Latte')); // show the order button too
      await tester.pumpAndSettle();
      await meetsAllGuidelines(tester);

      await tester.tap(find.byIcon(Icons.receipt_long));
      await tester.pumpAndSettle();
      await meetsAllGuidelines(tester);
      semantics.dispose();
    });
  }
}
