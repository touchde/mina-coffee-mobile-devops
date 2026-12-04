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
    final order = await MinaApi(client: client).placeOrder(
      customer: 'Dara',
      member: true,
      quantities: {'latte': 2, 'croissant': 1},
    );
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
}
