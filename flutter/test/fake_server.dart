// A stand-in for the server in widget tests: answers like the real one.
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

MockClient fakeServer() => MockClient((request) async {
  final query = jsonDecode(request.body)['query'] as String;
  if (query.contains('placeOrder')) {
    return http.Response(
      '{"data":{"placeOrder":{"id":"ORD-1001","total":14080,"readyInMinutes":9}}}',
      200,
    );
  }
  return http.Response(
    '{"data":{"menu":['
    '{"id":"latte","name":"Latte","price":6000},'
    '{"id":"croissant","name":"Croissant","price":4000}]}}',
    200,
  );
});
