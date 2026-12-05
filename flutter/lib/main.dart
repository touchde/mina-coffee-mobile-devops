import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'app_version.dart';
import 'l10n/app_localizations.dart';
import 'menu_screen.dart';
import 'token_store.dart';

void main() {
  final api = MinaApi();
  // Errors nobody caught go to the server's log, with this app's version.
  FlutterError.onError = (details) {
    FlutterError.presentError(details); // still printed, as before
    api.reportError(details.exceptionAsString());
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    api.reportError('$error');
    return false; // not handled here: still printed
  };
  runApp(MinaCoffeeApp(api: api, tokenStore: SecureTokenStore()));
}

class MinaCoffeeApp extends StatelessWidget {
  const MinaCoffeeApp({
    super.key,
    required this.api,
    required this.tokenStore,
    this.locale,
    this.version = appVersion,
  });

  final MinaApi api;
  final TokenStore tokenStore;

  /// The language to show; null follows the phone's language (Khmer or English).
  final Locale? locale;

  /// This build's version, compared with the oldest version the server accepts.
  final String version;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mina Coffee',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF6B3E26)),
      locale: locale,
      // The app's own texts, then Material's (buttons, tooltips) for the same language.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: MenuScreen(api: api, tokenStore: tokenStore, version: version),
    );
  }
}
