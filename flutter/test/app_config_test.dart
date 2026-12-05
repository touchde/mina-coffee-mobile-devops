import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mina_coffee/api.dart';
import 'package:mina_coffee/app_config.dart';
import 'package:mina_coffee/main.dart';
import 'package:mina_coffee/token_store.dart';

import 'fake_server.dart';

void main() {
  test('versions are compared number by number', () {
    expect(isOlder('0.4.0 (52)', '0.4.1'), isTrue);
    expect(isOlder('0.4.1 (55)', '0.4.1'), isFalse);
    expect(isOlder('0.10.0 (90)', '0.4.1'), isFalse); // 10 > 4, not "1" < "4"
    expect(isOlder('development build', '9.9.9'), isFalse);
  });

  test('a flag the server does not mention is on', () {
    final config = AppConfig.fromJson({
      'flags': [
        {'name': 'savedBasket', 'enabled': false},
      ],
      'minimumVersion': '0.0.0',
    });
    expect(config.isEnabled('savedBasket'), isFalse);
    expect(config.isEnabled('somethingNew'), isTrue);
  });

  test('every request says which version sent it', () async {
    final headers = <String?>[];
    final api = MinaApi(
      client: fakeServer(
        seen: (request) => headers.add(request.headers['x-app-version']),
      ),
    );
    await api.menu();
    expect(headers, [
      'development build',
    ]); // flutter test passes no APP_VERSION
  });

  test('a report that cannot be sent is dropped', () async {
    final api = MinaApi(
      client: MockClient((_) async => throw http.ClientException('offline')),
    );
    await api.reportError('Bad state'); // completes, does not throw
  });

  testWidgets('a version the server no longer accepts asks for an update', (
    tester,
  ) async {
    await tester.pumpWidget(
      MinaCoffeeApp(
        api: MinaApi(client: fakeServer(minimumVersion: '0.4.1')),
        tokenStore: MemoryTokenStore(),
        version: '0.4.0 (52)',
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(
        'This version (0.4.0 (52)) can no longer order. Please update Mina Coffee.',
      ),
      findsOneWidget,
    );
    expect(find.text('Latte'), findsNothing);
  });

  testWidgets('the oldest accepted version itself still orders', (
    tester,
  ) async {
    await tester.pumpWidget(
      MinaCoffeeApp(
        api: MinaApi(client: fakeServer(minimumVersion: '0.4.1')),
        tokenStore: MemoryTokenStore(),
        version: '0.4.1 (55)',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Latte'), findsOneWidget);
  });
}
