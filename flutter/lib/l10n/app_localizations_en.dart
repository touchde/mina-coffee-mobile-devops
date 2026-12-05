// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get member => 'Member (20% off)';

  @override
  String price(int price) {
    return '$price riel';
  }

  @override
  String orderButton(int count) {
    return 'Order $count';
  }

  @override
  String orderPlaced(String id, int total) {
    return '$id: $total riel';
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
}
