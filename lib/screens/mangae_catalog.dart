import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import "package:supabase_flutter/supabase_flutter.dart";
import 'catalog_bloc/catalog_bloc.dart';
import 'catalog_bloc/catalog_event.dart';
import 'catalog_bloc/catalog_state.dart';

class CatalogManagementScreen extends StatelessWidget {
  const CatalogManagementScreen({super.key});

  Future<void> _showForm(BuildContext context, {Map<String, dynamic>? item}) async {
    final nameController = TextEditingController(text: item?['name'] ?? "");
    final priceController = TextEditingController(text: item?['price']?.toString() ?? "");
    final descriptionController = TextEditingController(text: item?['description'] ?? "");
    final stockController = TextEditingController(text: item?['available_stock']?.toString() ?? "");
    String? imageUrl = item?['image_url'];

    final picker = ImagePicker();
    final supabase = Supabase.instance.client;

    Future<void> _pickAndUploadImage(BuildContext dialogContext) async {
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile == null) return;

      final bytes = await pickedFile.readAsBytes();
      final fileName = "${DateTime.now().millisecondsSinceEpoch}_${pickedFile.name}";

      try {
        await supabase.storage.from('catalog-images').uploadBinary(
          fileName,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );

        final publicUrl = supabase.storage.from('catalog-images').getPublicUrl(fileName);
        imageUrl = publicUrl;

        if (dialogContext.mounted) {
          ScaffoldMessenger.of(dialogContext).showSnackBar(
            const SnackBar(content: Text("Image uploaded successfully")),
          );
        }
      } catch (e) {
        if (dialogContext.mounted) {
          ScaffoldMessenger.of(dialogContext).showSnackBar(
            SnackBar(content: Text("Upload failed: $e")),
          );
        }
      }
    }

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(item == null ? "Add New Dress" : "Edit Dress"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: "Name")),
              TextField(controller: priceController, decoration: const InputDecoration(labelText: "Price"), keyboardType: TextInputType.number),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.image, color: Colors.blueAccent),
                    onPressed: () => _pickAndUploadImage(dialogContext),
                  ),
                  Expanded(
                    child: Text(
                      imageUrl ?? "No image selected",
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              TextField(controller: descriptionController, decoration: const InputDecoration(labelText: "Description")),
              TextField(controller: stockController, decoration: const InputDecoration(labelText: "Available Stock"), keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (item == null) {
                context.read<CatalogBloc>().add(AddCatalogItem(
                  name: nameController.text,
                  price: int.tryParse(priceController.text) ?? 0,
                  imageUrl: imageUrl ?? "",
                  description: descriptionController.text,
                  availableStock: int.tryParse(stockController.text) ?? 0,
                ));
              } else {
                context.read<CatalogBloc>().add(UpdateCatalogItem(
                  id: item['id'],
                  name: nameController.text,
                  price: int.tryParse(priceController.text) ?? 0,
                  imageUrl: imageUrl ?? "",
                  description: descriptionController.text,
                  availableStock: int.tryParse(stockController.text) ?? 0,
                ));
              }
              Navigator.pop(dialogContext);
            },
            child: Text(item == null ? "Add" : "Update"),
          ),
        ],
      ),
    );
  }

  Widget buildCatalogItem(BuildContext context, Map<String, dynamic> item) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: item['image_url'] != null && item['image_url'].toString().isNotEmpty
                  ? Image.network(item['image_url'], width: 70, height: 70, fit: BoxFit.cover)
                  : Container(
                width: 70,
                height: 70,
                color: Colors.grey.shade300,
                child: const Icon(Icons.shopping_bag, size: 32, color: Colors.black54),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item['name'] ?? 'Unnamed', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text("PKR ${item['price']} • Stock: ${item['available_stock']}", style: const TextStyle(color: Colors.black87)),
                  const SizedBox(height: 4),
                  Text(item['description'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black54)),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blueAccent),
                  onPressed: () => _showForm(context, item: item),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: () => context.read<CatalogBloc>().add(DeleteCatalogItem(item['id'])),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Manage Catalog")),
      body: BlocConsumer<CatalogBloc, CatalogState>(
        listener: (context, state) {
          if (state is CatalogError && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          if (state is CatalogLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is CatalogLoaded) {
            return ListView.builder(
              itemCount: state.items.length,
              itemBuilder: (context, index) => buildCatalogItem(context, state.items[index]),
            );
          }
          return const Center(child: Text("No catalog items found"));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
