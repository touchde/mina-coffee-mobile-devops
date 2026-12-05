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
  final int readyInMinutes; // needs server 1.2.0 or later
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

/// A member after signing in: the token to send with requests, and the name to show.
class SignedIn {
  const SignedIn({required this.token, required this.name});

  final String token;
  final String name;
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

  /// The signed-in member's token, sent with every request; null for a guest.
  String? token;

  Future<Map<String, dynamic>> _query(
    String query, [
    Map<String, dynamic> variables = const {},
  ]) async {
    final response = await _client.post(
      Uri.parse(url),
      headers: {
        'content-type': 'application/json',
        // The server logs each request with the version that sent it.
        'x-app-version': appVersion,
        if (token != null) 'authorization': 'Bearer $token',
      },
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

  /// The flags and the oldest version that may order; needs server 1.3.0 or later.
  Future<AppConfig> appConfig() async {
    final data = await _query(
      '{ appConfig { flags { name enabled } minimumVersion } }',
    );
    return AppConfig.fromJson(data['appConfig'] as Map<String, dynamic>);
  }

  /// Sends an error the app caught to the server's log. It never throws: a report that
  /// cannot be sent is dropped, so reporting an error cannot cause another one.
  Future<void> reportError(String message) async {
    try {
      await _query(
        r'mutation ($message: String!) { reportError(message: $message) }',
        {'message': message},
      );
    } on Object {
      // No network, or a server older than 1.3.0: nothing more to do.
    }
  }

  /// The server's version, such as "1.5.0"; needs server 1.5.0 or later.
  Future<String> serverVersion() async {
    final data = await _query('{ serverVersion }');
    return data['serverVersion'] as String;
  }

  Future<List<MenuItem>> menu() async {
    final data = await _query('{ menu { id name price } }');
    return (data['menu'] as List<dynamic>)
        .map((item) => MenuItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Signs a member in; the caller keeps the token.
  Future<SignedIn> signIn({required String phone, required String pin}) async {
    final data = await _query(
      r'''
      mutation ($phone: String!, $pin: String!) {
        signIn(phone: $phone, pin: $pin) { token member { name } }
      }''',
      {'phone': phone, 'pin': pin},
    );
    final signIn = data['signIn'] as Map<String, dynamic>;
    return SignedIn(
      token: signIn['token'] as String,
      name: (signIn['member'] as Map<String, dynamic>)['name'] as String,
    );
  }

  /// The signed-in member's name, or null when [token] is missing, changed, or expired.
  Future<String?> me() async {
    final data = await _query('{ me { name } }');
    return (data['me'] as Map<String, dynamic>?)?['name'] as String?;
  }

  /// Places an order; [quantities] maps menu item ids to how many.
  /// The server gives the member discount when [token] belongs to a member.
  Future<PlacedOrder> placeOrder({required Map<String, int> quantities}) async {
    final data = await _query(
      r'''
      mutation ($lines: [OrderLineInput!]!) {
        placeOrder(lines: $lines) { id total readyInMinutes }
      }''',
      {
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
      readyInMinutes: order['readyInMinutes'] as int,
    );
  }

  /// The signed-in member's orders, newest first.
  Future<List<PastOrder>> myOrders() async {
    final data = await _query(
      '{ myOrders { id total placedAt lines { quantity } } }',
    );
    return (data['myOrders'] as List<dynamic>)
        .map((order) => PastOrder.fromJson(order as Map<String, dynamic>))
        .toList();
  }
}
