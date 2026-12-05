import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'l10n/app_localizations.dart';
import 'menu_screen.dart';
import 'token_store.dart';

void main() {
  runApp(MinaCoffeeApp(api: MinaApi(), tokenStore: SecureTokenStore()));
}

class MinaCoffeeApp extends StatelessWidget {
  const MinaCoffeeApp({
    super.key,
    required this.api,
    required this.tokenStore,
    this.locale,
  });

  final MinaApi api;
  final TokenStore tokenStore;

  /// The language to show; null follows the phone's language (Khmer or English).
  final Locale? locale;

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
      home: MenuScreen(api: api, tokenStore: tokenStore),
    );
  }
}
