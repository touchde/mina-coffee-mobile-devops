// The ordering screen: the menu from the server, a basket, and the order button.
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'history_screen.dart';
import 'l10n/app_localizations.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key, required this.api});

  final MinaApi api;

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  late final Future<List<MenuItem>> _menu = widget.api.menu();
  final Map<String, int> _basket = {};
  bool _member = false;
  String? _message;

  int get _count => _basket.values.fold(0, (sum, n) => sum + n);

  Future<void> _order() async {
    try {
      final order = await widget.api.placeOrder(
        customer: 'Dara',
        member: _member,
        quantities: _basket,
      );
      setState(() {
        _basket.clear();
        _message = AppLocalizations.of(context)
            .orderPlaced(order.id, order.total);
      });
    } on Exception catch (error) {
      setState(
        () => _message = AppLocalizations.of(context).orderFailed('$error'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mina Coffee'),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long),
            tooltip: text.yourOrders,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    HistoryScreen(api: widget.api, customer: 'Dara'),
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
              SwitchListTile(
                title: Text(text.member),
                value: _member,
                onChanged: (value) => setState(() => _member = value),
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
              onPressed: _order,
              label: Text(text.orderButton(_count)),
            ),
    );
  }
}
