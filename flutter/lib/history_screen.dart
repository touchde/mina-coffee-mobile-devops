// The customer's past orders, newest first, from the server.
import 'package:material_ui/material_ui.dart';

import 'api.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.api, required this.customer});

  final MinaApi api;
  final String customer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your orders')),
      body: FutureBuilder(
        future: api.orders(customer),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Orders not available: ${snapshot.error}'),
            );
          }
          final orders = snapshot.data;
          if (orders == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (orders.isEmpty) {
            return const Center(child: Text('No orders yet'));
          }
          return ListView(
            children: [
              for (final order in orders)
                ListTile(
                  title: Text(order.id),
                  subtitle: Text(
                    order.items == 1 ? '1 item' : '${order.items} items',
                  ),
                  trailing: Text('${order.total} riel'),
                ),
            ],
          );
        },
      ),
    );
  }
}
