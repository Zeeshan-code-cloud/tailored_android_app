// orders_overview_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'order_bloc/order_bloc.dart';
import 'order_bloc/order_event.dart';
import 'order_bloc/order_state.dart';

class OrdersOverviewScreen extends StatelessWidget {
  const OrdersOverviewScreen({super.key});

  static const statuses = [
    'pending',
    'in_progress',
    'ready',
    'completed',
    'cancelled',
  ];

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrdersBloc()..add(LoadOrders()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text("View Orders"),
          actions: [
            // Filter by status
            BlocBuilder<OrdersBloc, OrdersState>(
              builder: (context, state) {
                final currentFilter = state is OrdersLoaded ? state.statusFilter : null;
                return DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: currentFilter?.isNotEmpty == true ? currentFilter : null,
                    hint: const Text("Filter"),
                    items: [
                      const DropdownMenuItem(value: '', child: Text("All")),
                      ...statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))),
                    ],
                    onChanged: (val) {
                      final filter = (val == null || val.isEmpty) ? null : val;
                      context.read<OrdersBloc>().add(LoadOrders(statusFilter: filter));
                    },
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => context.read<OrdersBloc>().add(LoadOrders()),
            ),
          ],
        ),
        body: BlocConsumer<OrdersBloc, OrdersState>(
          listener: (context, state) {
            if (state is OrdersError) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is OrdersLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is OrdersLoaded) {
              if (state.orders.isEmpty) {
                return const Center(child: Text("No orders found"));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: state.orders.length,
                itemBuilder: (context, index) {
                  final order = state.orders[index];
                  final id = order['id'] as int;
                  final customer = order['full_name'] ?? 'Unknown';
                  final item = order['product_name'] ?? '—';
                  final status = order['status'] ?? 'pending';
                  final price = order['product_price'] ?? 0;
                  final imageUrl = order['product_image'] ?? '';
                  final phone = order['phone'] ?? '';
                  final size = order['size'] ?? '';
                  final address = order['address'] ?? '';
                  final postalCode = order['postal_code'] ?? '';
                  final paymentType = order['payment_type'] ?? '';
                  final quantity = order['quantity'] ?? 1;
                  final createdAt = order['created_at'] ?? '';

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ListTile(
                            leading: imageUrl.isNotEmpty
                                ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                imageUrl,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                const Icon(Icons.shopping_bag, size: 40),
                              ),
                            )
                                : const Icon(Icons.shopping_bag, size: 40),
                            title: Text(item,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16)),
                            subtitle: Text(customer),
                          ),
                          const SizedBox(height: 8),
                          Text("Status: $status",
                              style: const TextStyle(color: Colors.black54)),
                          Text("Price: PKR $price"),
                          Text("Quantity: $quantity • Size: $size"),
                          Text("Phone: $phone"),
                          Text("Address: $address, $postalCode"),
                          Text("Payment: $paymentType"),
                          Text("Created: $createdAt"),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              DropdownButton<String>(
                                value: status,
                                items: OrdersOverviewScreen.statuses
                                    .map((s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(s),
                                ))
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    context.read<OrdersBloc>().add(
                                        UpdateOrderStatus(id: id, status: val));
                                  }
                                },
                              ),
                              const SizedBox(width: 12),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text("Delete order"),
                                      content: Text(
                                          "Are you sure you want to delete order #$id?"),
                                      actions: [
                                        TextButton(
                                            onPressed: () => Navigator.pop(context),
                                            child: const Text("Cancel")),
                                        ElevatedButton(
                                          onPressed: () {
                                            context
                                                .read<OrdersBloc>()
                                                .add(DeleteOrder(id));
                                            Navigator.pop(context);
                                          },
                                          child: const Text("Delete"),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }
            return const SizedBox.shrink();
          },
        )

      ),
    );
  }
}
