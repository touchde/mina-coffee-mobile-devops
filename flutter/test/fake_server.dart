// A stand-in for the server in widget tests: answers like the real one.
// Dara signs in with 012345678 and PIN 2468 and gets the token "token-dara".
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// [minimumVersion] is the oldest version the server lets order, [savedBasket] its flag;
/// [seen] receives every request.
MockClient fakeServer({
  String minimumVersion = '0.0.0',
  bool savedBasket = true,
  void Function(http.Request request)? seen,
}) => MockClient((request) async {
  seen?.call(request);
  final query = jsonDecode(request.body)['query'] as String;
  final variables = jsonDecode(request.body)['variables'] as Map?;
  final signedIn = request.headers['authorization'] == 'Bearer token-dara';
  if (query.contains('appConfig')) {
    return http.Response(
      '{"data":{"appConfig":{"flags":[{"name":"savedBasket","enabled":$savedBasket}],'
      '"minimumVersion":"$minimumVersion"}}}',
      200,
    );
  }
  if (query.contains('serverVersion')) {
    return http.Response('{"data":{"serverVersion":"1.5.0"}}', 200);
  }
  if (query.contains('reportError')) {
    return http.Response('{"data":{"reportError":true}}', 200);
  }
  if (query.contains('signIn(')) {
    if (variables?['phone'] == '012345678' && variables?['pin'] == '2468') {
      return http.Response(
        '{"data":{"signIn":{"token":"token-dara","member":{"name":"Dara"}}}}',
        200,
      );
    }
    return http.Response(
      '{"errors":[{"message":"Wrong phone number or PIN"}]}',
      200,
    );
  }
  if (query.contains('me {')) {
    return http.Response(
      signedIn ? '{"data":{"me":{"name":"Dara"}}}' : '{"data":{"me":null}}',
      200,
    );
  }
  if (query.contains('myOrders')) {
    if (!signedIn) {
      return http.Response(
        '{"errors":[{"message":"Sign in to see your orders"}]}',
        200,
      );
    }
    return http.Response(
      '{"data":{"myOrders":['
      '{"id":"ORD-1002","total":5280,"placedAt":"2026-12-04T09:15:00.000Z",'
      '"lines":[{"quantity":1}]},'
      '{"id":"ORD-1001","total":14080,"placedAt":"2026-12-04T08:30:00.000Z",'
      '"lines":[{"quantity":2},{"quantity":1}]}]}}',
      200,
    );
  }
  if (query.contains('placeOrder')) {
    // Two lattes and a croissant: 14080 riel for a member, 17600 for a guest; ready in 9 minutes.
    return http.Response(
      '{"data":{"placeOrder":{"id":"ORD-1001","total":${signedIn ? 14080 : 17600},'
      '"readyInMinutes":9}}}',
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
