abstract class CatalogEvent {}

class LoadCatalog extends CatalogEvent {

}

class AddCatalogItem extends CatalogEvent {
  final String name;
  final int price;
  final String imageUrl;
  final String description;
  final int availableStock;

  AddCatalogItem({
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.description,
    required this.availableStock,
  });
}

class UpdateCatalogItem extends CatalogEvent {
  final int id;
  final String name;
  final int price;
  final String imageUrl;
  final String description;
  final int availableStock;

  UpdateCatalogItem({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.description,
    required this.availableStock,
  });
}

class DeleteCatalogItem extends CatalogEvent {
  final int id;
  DeleteCatalogItem(this.id);
}
