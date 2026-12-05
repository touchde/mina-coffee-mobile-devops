import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mina_coffee/api.dart';
import 'package:mina_coffee/main.dart';
import 'package:mina_coffee/token_store.dart';

import 'fake_server.dart';

void main() {
  testWidgets('the menu and the history in Khmer', (tester) async {
    await tester.pumpWidget(
      MinaCoffeeApp(
        api: MinaApi(client: fakeServer()),
        tokenStore: MemoryTokenStore('token-dara'),
        locale: const Locale('km'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Dara សមាជិក (បញ្ចុះ 20%)'), findsOneWidget);
    expect(find.text('6000 រៀល'), findsOneWidget);

    await tester.tap(find.text('Latte')); // menu names come from the server
    await tester.pumpAndSettle();
    expect(find.text('កុម្ម៉ង់ 1'), findsOneWidget);

    await tester.tap(find.byTooltip('ការកុម្ម៉ង់របស់អ្នក'));
    await tester.pumpAndSettle();
    expect(find.text('3 មុខ'), findsOneWidget);
    expect(find.text('14080 រៀល'), findsOneWidget);
  });
}
