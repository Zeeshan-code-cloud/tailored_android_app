// events.dart
abstract class OrdersEvent {}

class LoadOrders extends OrdersEvent {
  final String? statusFilter; // optional filter
  LoadOrders({this.statusFilter});
}

class UpdateOrderStatus extends OrdersEvent {
  final int id;
  final String status;
  UpdateOrderStatus({required this.id, required this.status});
}

class DeleteOrder extends OrdersEvent {
  final int id;
  DeleteOrder(this.id);
}
