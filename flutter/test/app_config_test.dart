import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mina_coffee/api.dart';
import 'package:mina_coffee/app_config.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mina_coffee/main.dart';

import 'fake_server.dart';

void main() {
  test('compares versions by their numbers', () {
    expect(isOlder('0.3.0 (28)', '0.4.0'), isTrue);
    expect(isOlder('0.4.0 (31)', '0.4.0'), isFalse);
    expect(isOlder('0.10.0 (90)', '0.9.0'), isFalse);
    expect(isOlder('development build', '9.9.9'), isFalse);
  });

  test('the request carries the app version', () async {
    late http.Request sent;
    final client = MockClient((request) async {
      sent = request;
      return http.Response('{"data":{"menu":[]}}', 200);
    });
    await MinaApi(client: client).menu();
    expect(sent.headers['x-app-version'], 'development build');
  });

  testWidgets('with the readyTime flag off, the ready time is hidden', (
    tester,
  ) async {
    final client = fakeServer(
      config:
          '{"data":{"appConfig":{"flags":[{"name":"readyTime","enabled":false}],'
          '"minimumVersion":"0.4.0"}}}',
    );
    await tester.pumpWidget(MinaCoffeeApp(api: MinaApi(client: client)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Latte'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Order 1'));
    await tester.pumpAndSettle();
    expect(find.text('ORD-1001: 14080 riel'), findsOneWidget);
  });

  testWidgets('an old server without appConfig still shows the menu', (
    tester,
  ) async {
    final client = fakeServer(
      config: r'{"errors":[{"message":"Cannot query field \"appConfig\" on type \"Query\"."}]}',
    );
    await tester.pumpWidget(MinaCoffeeApp(api: MinaApi(client: client)));
    await tester.pumpAndSettle();
    expect(find.text('Latte'), findsOneWidget);
  });

  testWidgets('the update screen names the version needed', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: UpdateScreen(minimumVersion: '0.4.0')),
    );
    expect(
      find.text(
        'Please update Mina Coffee.\n\n'
        'This is version development build; ordering needs 0.4.0 or newer.',
      ),
      findsOneWidget,
    );
  });

  test('an error report is sent to the server', () async {
    late String body;
    final client = MockClient((request) async {
      body = request.body;
      return http.Response('{"data":{"reportError":true}}', 200);
    });
    await MinaApi(client: client).reportError('Bad state: no element');
    expect(body, contains('Bad state: no element'));
  });

  test('a failed error report does not throw', () async {
    final client = MockClient((request) async => http.Response('{}', 500));
    await MinaApi(client: client).reportError('Bad state: no element');
  });
}
