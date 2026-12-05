// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String price(int price) {
    return '$price riel';
  }

  @override
  String orderButton(int count) {
    return 'Order $count';
  }

  @override
  String orderPlaced(String id, int total, int minutes) {
    return '$id: $total riel, ready in $minutes min';
  }

  @override
  String orderFailed(String error) {
    return 'Could not order: $error';
  }

  @override
  String menuNotAvailable(String error) {
    return 'Menu not available: $error';
  }

  @override
  String get yourOrders => 'Your orders';

  @override
  String get noOrders => 'No orders yet';

  @override
  String ordersNotAvailable(String error) {
    return 'Orders not available: $error';
  }

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get signInForDiscount => 'Members: sign in for 20% off';

  @override
  String signedInAs(String name) {
    return '$name, member (20% off)';
  }

  @override
  String get signOut => 'Sign out';

  @override
  String get about => 'About';

  @override
  String get signIn => 'Sign in';

  @override
  String get phone => 'Phone number';

  @override
  String get pin => 'PIN';

  @override
  String signInFailed(String error) {
    return 'Could not sign in: $error';
  }

  @override
  String updateRequired(String version) {
    return 'This version ($version) can no longer order. Please update Mina Coffee.';
  }

  @override
  String aboutVersions(String app, String server) {
    return 'App: $app\nServer: $server';
  }

  @override
  String get serverVersionUnknown => 'unknown';
}
