// The ordering screen: the menu from the server, a basket, the order button, and sign-in for members.
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'app_config.dart';
import 'app_version.dart';
import 'basket_store.dart';
import 'history_screen.dart';
import 'l10n/app_localizations.dart';
import 'sign_in_screen.dart';
import 'token_store.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({
    super.key,
    required this.api,
    required this.tokenStore,
    this.version = appVersion,
    required this.basketStore,
  });

  final MinaApi api;
  final TokenStore tokenStore;
  final String version;
  final BasketStore basketStore;

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  late final Future<List<MenuItem>> _menu = widget.api.menu();
  final Map<String, int> _basket = {};
  String? _memberName; // null for a guest
  String? _message;
  bool _sending = false; // an order is on its way to the server
  AppConfig _config = AppConfig.defaults; // until the server answers

  @override
  void initState() {
    super.initState();
    _loadConfig();
    _restoreSignIn();
  }

  // The server's flags and oldest version. A server older than 1.3.0, or no network,
  // leaves the defaults: the app works as before.
  Future<void> _loadConfig() async {
    try {
      final config = await widget.api.appConfig();
      if (mounted) setState(() => _config = config);
    } on Exception {
      // Keep the defaults.
    }
    await _restoreBasket();
  }

  // The basket from the last launch, unless the server switched the flag off: then the saved
  // basket is deleted, so whatever is wrong with it is gone too.
  Future<void> _restoreBasket() async {
    if (!_config.isEnabled('savedBasket')) {
      await widget.basketStore.write({});
      return;
    }
    final saved = await widget.basketStore.read();
    // A basket saved days ago can hold items the shop no longer sells: keep only what is
    // on today's menu, or every order would fail.
    try {
      final menu = {for (final item in await _menu) item.id};
      saved.removeWhere((id, _) => !menu.contains(id));
    } on Exception {
      return; // no menu, so nothing can be ordered anyway
    }
    if (mounted) {
      setState(() => _basket.addAll(saved));
      _saveBasket();
    }
  }

  // Called after every change to the basket.
  void _saveBasket() {
    if (_config.isEnabled('savedBasket')) widget.basketStore.write(_basket);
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

  // A server older than 1.5.0, or no network: null, shown as "unknown".
  Future<String?> _serverVersion() async {
    try {
      return await widget.api.serverVersion();
    } on Exception {
      return null;
    }
  }

  int get _count => _basket.values.fold(0, (sum, n) => sum + n);

  Future<void> _order() async {
    setState(() => _sending = true); // a second tap now does nothing
    try {
      final order = await widget.api.placeOrder(quantities: _basket);
      setState(() {
        _basket.clear();
        _saveBasket();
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
    // A version the server no longer accepts cannot order: it asks for an update instead.
    if (isOlder(widget.version, _config.minimumVersion)) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mina Coffee')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              text.updateRequired(widget.version),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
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
                // The app's version, and the server's: what support asks first.
                content: FutureBuilder(
                  future: _serverVersion(),
                  builder: (context, snapshot) => Text(
                    text.aboutVersions(
                      widget.version,
                      snapshot.data ?? text.serverVersionUnknown,
                    ),
                  ),
                ),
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
                    _saveBasket();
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
