// states.dart
abstract class OrdersState {}

class OrdersInitial extends OrdersState {}

class OrdersLoading extends OrdersState {}

class OrdersLoaded extends OrdersState {
  final List<Map<String, dynamic>> orders;
  final String? statusFilter;
  OrdersLoaded(this.orders, {this.statusFilter});
}

class OrdersError extends OrdersState {
  final String message;
  OrdersError(this.message);
}
