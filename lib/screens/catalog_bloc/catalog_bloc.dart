import 'catalog_event.dart';
import 'catalog_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
   final supabase = Supabase.instance.client;
  late final user = supabase.auth.currentUser;
  late final userid = user?.id;
  CatalogBloc() : super(CatalogInitial()) {
    on<LoadCatalog>(_onLoadCatalog);
    on<AddCatalogItem>(_onAddCatalogItem);
    on<UpdateCatalogItem>(_onUpdateCatalogItem);
    on<DeleteCatalogItem>(_onDeleteCatalogItem);
  }

  Future<void> _onLoadCatalog(LoadCatalog event, Emitter<CatalogState> emit) async {
    emit(CatalogLoading());
    try {
      final response = await supabase.from('catalog').select();
      emit(CatalogLoaded(List<Map<String, dynamic>>.from(response)));
    } catch (e) {
      emit(CatalogError("Failed to load catalog: $e"));
    }
  }

  Future<void> _onAddCatalogItem(AddCatalogItem event, Emitter<CatalogState> emit) async {
    try {
      await supabase.from('catalog').insert({
        "userId" : userid,
        'name': event.name,
        'price': event.price,
        'image_url': event.imageUrl,
        'description': event.description,
        'available_stock': event.availableStock,
        'created_at': DateTime.now().toIso8601String(),
      });
      add(LoadCatalog()); // refresh
    } catch (e) {
      emit(CatalogError("Failed to add item: $e"));
    }
  }

  Future<void> _onUpdateCatalogItem(UpdateCatalogItem event, Emitter<CatalogState> emit) async {
    try {
      await supabase.from('catalog').update({
        'name': event.name,
        'price': event.price,
        'image_url': event.imageUrl,
        'description': event.description,
        'available_stock': event.availableStock,
      }).eq('id', event.id);
      add(LoadCatalog()); // refresh
    } catch (e) {
      emit(CatalogError("Failed to update item: $e"));
    }
  }

  Future<void> _onDeleteCatalogItem(DeleteCatalogItem event, Emitter<CatalogState> emit) async {
    try {
      await supabase.from('catalog').delete().eq('id', event.id);
      add(LoadCatalog()); // refresh
    } catch (e) {
      emit(CatalogError("Failed to delete item: $e"));
    }
  }
}
