// The ordering screen: the menu from the server, a basket, and the order button.
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'app_config.dart';
import 'app_version.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key, required this.api, required this.config});

  final MinaApi api;
  final AppConfig config;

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
        // The flag "readyTime" can hide the ready time from the server, without a new app.
        _message = widget.config.isEnabled('readyTime')
            ? '${order.id}: ${order.total} riel, ready in ${order.readyInMinutes} minutes'
            : '${order.id}: ${order.total} riel';
      });
    } on Exception catch (error) {
      setState(() => _message = 'Could not order: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mina Coffee'),
        actions: [
          // The version, for support and testers: "Which version do you have?"
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'About',
            onPressed: () => showAboutDialog(
              context: context,
              applicationName: 'Mina Coffee',
              applicationVersion: appVersion,
            ),
          ),
        ],
      ),
      body: FutureBuilder(
        future: _menu,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Menu not available: ${snapshot.error}'));
          }
          final menu = snapshot.data;
          if (menu == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            children: [
              SwitchListTile(
                title: const Text('Member (20% off)'),
                value: _member,
                onChanged: (value) => setState(() => _member = value),
              ),
              for (final item in menu)
                ListTile(
                  title: Text(item.name),
                  subtitle: Text('${item.price} riel'),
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
              label: Text('Order $_count'),
            ),
    );
  }
}
