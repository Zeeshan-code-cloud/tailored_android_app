// order_bloc/order_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'order_event.dart';
import 'order_state.dart';

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  final supabase = Supabase.instance.client;

  OrdersBloc() : super(OrdersInitial()) {
    on<LoadOrders>(_onLoadOrders);
    on<UpdateOrderStatus>(_onUpdateOrderStatus);
    on<DeleteOrder>(_onDeleteOrder);
  }

  Future<void> _onLoadOrders(LoadOrders event, Emitter<OrdersState> emit) async {
    emit(OrdersLoading());
    try {
      var query = supabase
          .from('order')
          .select()
          .order('created_at', ascending: false);

      //  This won't work: query.eq(...) after select
      //  Instead, build the filter before select:
      if (event.statusFilter != null) {
        query = supabase
            .from('order')
            .select()
            .eq('status', event.statusFilter as String)
            .order('created_at', ascending: false);
      }

      final response = await query;
      emit(OrdersLoaded(List<Map<String, dynamic>>.from(response),
          statusFilter: event.statusFilter));
    } catch (e) {
      emit(OrdersError("Failed to load orders: $e"));
    }
  }


  Future<void> _onUpdateOrderStatus(UpdateOrderStatus event, Emitter<OrdersState> emit) async {
    try {
      await supabase.from('orders').update({'status': event.status}).eq('id', event.id);
      add(LoadOrders(statusFilter: state is OrdersLoaded ? (state as OrdersLoaded).statusFilter : null));
    } catch (e) {
      emit(OrdersError("Failed to update order status: $e"));
    }
  }

  Future<void> _onDeleteOrder(DeleteOrder event, Emitter<OrdersState> emit) async {
    try {
      await supabase.from('orders').delete().eq('id', event.id);
      add(LoadOrders(statusFilter: state is OrdersLoaded ? (state as OrdersLoaded).statusFilter : null));
    } catch (e) {
      emit(OrdersError("Failed to delete order: $e"));
    }
  }
}
