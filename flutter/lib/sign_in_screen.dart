// Members sign in with their phone number and PIN. On success the token is stored and the
// screen closes with the member's name.
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'l10n/app_localizations.dart';
import 'token_store.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, required this.api, required this.tokenStore});

  final MinaApi api;
  final TokenStore tokenStore;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _phone = TextEditingController();
  final _pin = TextEditingController();
  String? _error;

  Future<void> _signIn() async {
    try {
      final signedIn = await widget.api.signIn(
        phone: _phone.text.trim(),
        pin: _pin.text,
      );
      await widget.tokenStore.write(signedIn.token);
      widget.api.token = signedIn.token;
      if (mounted) Navigator.of(context).pop(signedIn.name);
    } on Exception catch (error) {
      setState(
        () => _error = AppLocalizations.of(context).signInFailed('$error'),
      );
    }
  }

  @override
  void dispose() {
    _phone.dispose();
    _pin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(text.signIn)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _phone,
            decoration: InputDecoration(labelText: text.phone),
            keyboardType: TextInputType.phone,
          ),
          TextField(
            controller: _pin,
            decoration: InputDecoration(labelText: text.pin),
            keyboardType: TextInputType.number,
            obscureText: true, // a PIN is never shown on screen
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _signIn, child: Text(text.signIn)),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(_error!),
            ),
        ],
      ),
    );
  }
}
