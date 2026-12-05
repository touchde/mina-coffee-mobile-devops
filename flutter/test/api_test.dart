import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mina_coffee/api.dart';

import 'fake_server.dart';

void main() {
  test('reads the menu', () async {
    final menu = await MinaApi(client: fakeServer()).menu();
    expect(menu.map((item) => item.name), ['Latte', 'Croissant']);
    expect(menu.first.price, 6000);
  });

  test('sends the basket as order lines', () async {
    late Map<String, dynamic> sent;
    final client = MockClient((request) async {
      sent = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(
        '{"data":{"placeOrder":{"id":"ORD-1001","total":14080,"readyInMinutes":9}}}',
        200,
      );
    });
    final order = await MinaApi(client: client)
        .placeOrder(quantities: {'latte': 2, 'croissant': 1});
    expect(order.id, 'ORD-1001');
    expect(order.readyInMinutes, 9);
    expect(sent['variables']['lines'], [
      {'itemId': 'latte', 'quantity': 2},
      {'itemId': 'croissant', 'quantity': 1},
    ]);
  });

  test('turns a GraphQL error into an exception', () async {
    final client = MockClient(
      (_) async => http.Response(
        '{"errors":[{"message":"No menu item \\"pizza\\""}]}',
        200,
      ),
    );
    expect(
      MinaApi(client: client).menu(),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'No menu item "pizza"',
        ),
      ),
    );
  });

  test('signs in, then sends the token with every request', () async {
    final api = MinaApi(client: fakeServer());
    final signedIn = await api.signIn(phone: '012345678', pin: '2468');
    expect(signedIn.name, 'Dara');
    expect(await api.me(), isNull); // the caller decides when to use the token
    api.token = signedIn.token;
    expect(await api.me(), 'Dara');
  });

  test('reads the order history and counts the items', () async {
    final api = MinaApi(client: fakeServer())..token = 'token-dara';
    final orders = await api.myOrders();
    expect(orders.map((order) => order.id), ['ORD-1002', 'ORD-1001']);
    expect(orders.last.items, 3);
    expect(orders.last.placedAt, DateTime.utc(2026, 12, 4, 8, 30));
  });
}
