// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Khmer Central Khmer (`km`).
class AppLocalizationsKm extends AppLocalizations {
  AppLocalizationsKm([String locale = 'km']) : super(locale);

  @override
  String price(int price) {
    return '$price រៀល';
  }

  @override
  String orderButton(int count) {
    return 'កុម្ម៉ង់ $count';
  }

  @override
  String orderPlaced(String id, int total, int minutes) {
    return '$id៖ $total រៀល រួចក្នុង $minutes នាទី';
  }

  @override
  String orderFailed(String error) {
    return 'កុម្ម៉ង់មិនបានទេ៖ $error';
  }

  @override
  String menuNotAvailable(String error) {
    return 'មិនអាចបង្ហាញម៉ឺនុយបានទេ៖ $error';
  }

  @override
  String get yourOrders => 'ការកុម្ម៉ង់របស់អ្នក';

  @override
  String get noOrders => 'មិនទាន់មានការកុម្ម៉ង់នៅឡើយទេ';

  @override
  String ordersNotAvailable(String error) {
    return 'មិនអាចបង្ហាញការកុម្ម៉ង់បានទេ៖ $error';
  }

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count មុខ',
    );
    return '$_temp0';
  }

  @override
  String get signInForDiscount => 'សមាជិក៖ ចូលគណនី ដើម្បីបានបញ្ចុះ 20%';

  @override
  String signedInAs(String name) {
    return '$name សមាជិក (បញ្ចុះ 20%)';
  }

  @override
  String get signOut => 'ចាកចេញ';

  @override
  String get about => 'អំពី';

  @override
  String get signIn => 'ចូលគណនី';

  @override
  String get phone => 'លេខទូរស័ព្ទ';

  @override
  String get pin => 'លេខ PIN';

  @override
  String signInFailed(String error) {
    return 'ចូលគណនីមិនបានទេ៖ $error';
  }

  @override
  String updateRequired(String version) {
    return 'កំណែនេះ ($version) មិនអាចកុម្ម៉ង់បានទៀតទេ។ សូមដំឡើងកំណែថ្មីរបស់ Mina Coffee។';
  }

  @override
  String aboutVersions(String app, String server) {
    return 'កម្មវិធី៖ $app\nម៉ាស៊ីនមេ៖ $server';
  }

  @override
  String get serverVersionUnknown => 'មិនស្គាល់';
}
