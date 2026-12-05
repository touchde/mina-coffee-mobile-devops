// The ordering screen: the menu from the server, a basket, the order button, and sign-in for members.
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'app_version.dart';
import 'history_screen.dart';
import 'l10n/app_localizations.dart';
import 'sign_in_screen.dart';
import 'token_store.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key, required this.api, required this.tokenStore});

  final MinaApi api;
  final TokenStore tokenStore;

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  late final Future<List<MenuItem>> _menu = widget.api.menu();
  final Map<String, int> _basket = {};
  String? _memberName; // null for a guest
  String? _message;
  bool _sending = false; // an order is on its way to the server

  @override
  void initState() {
    super.initState();
    _restoreSignIn();
  }

  // A token stored by an earlier launch signs the member in again, if the server still accepts it.
  Future<void> _restoreSignIn() async {
    final token = await widget.tokenStore.read();
    if (token == null) return;
    widget.api.token = token;
    try {
      final name = await widget.api.me();
      if (name == null) {
        await _signOut(); // expired, or signed with another secret
      } else if (mounted) {
        setState(() => _memberName = name);
      }
    } on Exception {
      // The server cannot be reached: the menu shows the error, and the token stays for next time.
    }
  }

  Future<void> _signIn() async {
    final name = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) =>
            SignInScreen(api: widget.api, tokenStore: widget.tokenStore),
      ),
    );
    if (name != null) setState(() => _memberName = name);
  }

  Future<void> _signOut() async {
    await widget.tokenStore.delete();
    widget.api.token = null;
    if (mounted) setState(() => _memberName = null);
  }

  int get _count => _basket.values.fold(0, (sum, n) => sum + n);

  Future<void> _order() async {
    setState(() => _sending = true); // a second tap now does nothing
    try {
      final order = await widget.api.placeOrder(quantities: _basket);
      setState(() {
        _basket.clear();
        _message = AppLocalizations.of(context)
            .orderPlaced(order.id, order.total, order.readyInMinutes);
      });
    } on Exception catch (error) {
      setState(
        () => _message = AppLocalizations.of(context).orderFailed('$error'),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mina Coffee'),
        actions: [
          // The version, for support and testers: "Which version do you have?"
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: text.about,
            // A plain dialog: Flutter's showAboutDialog also brings its license viewer, 1 MB more.
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Mina Coffee'),
                content: Text(appVersion),
              ),
            ),
          ),
          if (_memberName != null) // only members have an order history
            IconButton(
              icon: const Icon(Icons.receipt_long),
              tooltip: text.yourOrders,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => HistoryScreen(api: widget.api),
                ),
              ),
            ),
        ],
      ),
      body: FutureBuilder(
        future: _menu,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(text.menuNotAvailable('${snapshot.error}')),
            );
          }
          final menu = snapshot.data;
          if (menu == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            children: [
              if (_memberName == null)
                ListTile(
                  title: Text(text.signInForDiscount),
                  trailing: const Icon(Icons.login),
                  onTap: _signIn,
                )
              else
                ListTile(
                  title: Text(text.signedInAs(_memberName!)),
                  trailing: IconButton(
                    icon: const Icon(Icons.logout),
                    tooltip: text.signOut,
                    onPressed: _signOut,
                  ),
                ),
              for (final item in menu)
                ListTile(
                  title: Text(item.name),
                  subtitle: Text(text.price(item.price)),
                  trailing: Text('${_basket[item.id] ?? 0}'),
                  onTap: () => setState(() {
                    _basket.update(item.id, (n) => n + 1, ifAbsent: () => 1);
                    _message = null;
                  }),
                ),
              if (_message != null)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(_message!),
                ),
            ],
          );
        },
      ),
      floatingActionButton: _count == 0
          ? null
          : FloatingActionButton.extended(
              onPressed: _sending ? null : _order,
              label: Text(text.orderButton(_count)),
            ),
    );
  }
}
