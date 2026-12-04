// A stand-in for the server in widget tests: answers like the real one.
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// The server's answer to appConfig: the readyTime flag on, and 0.4.0 the oldest version.
const configOn =
    '{"data":{"appConfig":{"flags":[{"name":"readyTime","enabled":true}],'
    '"minimumVersion":"0.4.0"}}}';

MockClient fakeServer({String config = configOn}) =>
    MockClient((request) async {
      final query = jsonDecode(request.body)['query'] as String;
      if (query.contains('appConfig')) {
        return http.Response(config, 200);
      }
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
