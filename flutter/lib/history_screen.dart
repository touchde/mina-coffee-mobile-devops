// The customer's past orders, newest first, from the server.
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'l10n/app_localizations.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.api, required this.customer});

  final MinaApi api;
  final String customer;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(text.yourOrders)),
      body: FutureBuilder(
        future: api.orders(customer),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(text.ordersNotAvailable('${snapshot.error}')),
            );
          }
          final orders = snapshot.data;
          if (orders == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (orders.isEmpty) {
            return Center(child: Text(text.noOrders));
          }
          return ListView(
            children: [
              for (final order in orders)
                ListTile(
                  title: Text(order.id),
                  subtitle: Text(text.itemCount(order.items)),
                  trailing: Text(text.price(order.total)),
                ),
            ],
          );
        },
      ),
    );
  }
}
