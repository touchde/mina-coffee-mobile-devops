// A small GraphQL client for the Mina Coffee server: one POST per request.
import 'dart:convert';

import 'package:http/http.dart' as http;

/// The server's address; change it with --dart-define=API_URL=...
const apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://localhost:4000/graphql',
);

class MenuItem {
  const MenuItem({required this.id, required this.name, required this.price});

  final String id;
  final String name;
  final int price; // whole riel

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
    id: json['id'] as String,
    name: json['name'] as String,
    price: json['price'] as int,
  );
}

class PlacedOrder {
  const PlacedOrder({required this.id, required this.total});

  final String id;
  final int total;
}

/// An order from the customer's history.
class PastOrder {
  const PastOrder({
    required this.id,
    required this.total,
    required this.items,
    required this.placedAt,
  });

  final String id;
  final int total;
  final int items; // how many things were ordered, all lines together
  final DateTime placedAt;

  factory PastOrder.fromJson(Map<String, dynamic> json) => PastOrder(
    id: json['id'] as String,
    total: json['total'] as int,
    items: (json['lines'] as List<dynamic>).fold(
      0,
      (sum, line) => sum + ((line as Map<String, dynamic>)['quantity'] as int),
    ),
    placedAt: DateTime.parse(json['placedAt'] as String),
  );
}

class ApiException implements Exception {
  ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class MinaApi {
  MinaApi({http.Client? client, this.url = apiUrl})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String url;

  Future<Map<String, dynamic>> _query(
    String query, [
    Map<String, dynamic> variables = const {},
  ]) async {
    final response = await _client.post(
      Uri.parse(url),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({'query': query, 'variables': variables}),
    );
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final errors = body['errors'] as List<dynamic>?;
    if (errors != null && errors.isNotEmpty) {
      throw ApiException(
        (errors.first as Map<String, dynamic>)['message'] as String,
      );
    }
    return body['data'] as Map<String, dynamic>;
  }

  Future<List<MenuItem>> menu() async {
    final data = await _query('{ menu { id name price } }');
    return (data['menu'] as List<dynamic>)
        .map((item) => MenuItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Places an order; [quantities] maps menu item ids to how many.
  Future<PlacedOrder> placeOrder({
    required String customer,
    required bool member,
    required Map<String, int> quantities,
  }) async {
    final data = await _query(
      r'''
      mutation ($customer: String!, $member: Boolean!, $lines: [OrderLineInput!]!) {
        placeOrder(customer: $customer, member: $member, lines: $lines) { id total }
      }''',
      {
        'customer': customer,
        'member': member,
        'lines': [
          for (final MapEntry(:key, :value) in quantities.entries)
            {'itemId': key, 'quantity': value},
        ],
      },
    );
    final order = data['placeOrder'] as Map<String, dynamic>;
    return PlacedOrder(id: order['id'] as String, total: order['total'] as int);
  }

  /// The customer's orders, newest first.
  Future<List<PastOrder>> orders(String customer) async {
    final data = await _query(
      r'''
      query ($customer: String!) {
        orders(customer: $customer) { id total placedAt lines { quantity } }
      }''',
      {'customer': customer},
    );
    return (data['orders'] as List<dynamic>)
        .map((order) => PastOrder.fromJson(order as Map<String, dynamic>))
        .toList();
  }
}
