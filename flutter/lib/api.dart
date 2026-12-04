// A small GraphQL client for the Mina Coffee server: one POST per request.
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'app_config.dart';
import 'app_version.dart';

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
  const PlacedOrder({
    required this.id,
    required this.total,
    required this.readyInMinutes,
  });

  final String id;
  final int total;
  final int readyInMinutes;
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
      // The version lets the server count requests and errors per app version.
      headers: {
        'content-type': 'application/json',
        'x-app-version': appVersion,
      },
      body: jsonEncode({'query': query, 'variables': variables}),
    );
    if (response.statusCode != 200) {
      throw ApiException('Server error ${response.statusCode}');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final errors = body['errors'] as List<dynamic>?;
    if (errors != null && errors.isNotEmpty) {
      throw ApiException(
        (errors.first as Map<String, dynamic>)['message'] as String,
      );
    }
    return body['data'] as Map<String, dynamic>;
  }

  Future<AppConfig> appConfig() async {
    final data = await _query(
      '{ appConfig { flags { name enabled } minimumVersion } }',
    );
    return AppConfig.fromJson(data['appConfig'] as Map<String, dynamic>);
  }

  /// Sends an error the app caught to the server's log. Never throws: reporting must not crash.
  Future<void> reportError(String message) async {
    try {
      await _query(
        r'mutation ($message: String!) { reportError(message: $message) }',
        {'message': message},
      );
    } catch (_) {
      // Anything at all (no network, a server error, an unexpected answer):
      // the report is lost, the app goes on.
    }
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
        placeOrder(customer: $customer, member: $member, lines: $lines) {
          id
          total
          readyInMinutes
        }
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
    return PlacedOrder(
      id: order['id'] as String,
      total: order['total'] as int,
      readyInMinutes: order['readyInMinutes'] as int, // needs server 1.1.0
    );
  }
}
