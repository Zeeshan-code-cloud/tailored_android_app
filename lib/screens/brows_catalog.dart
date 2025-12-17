import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tailored_app/screens/catalog_bloc/catalog_bloc.dart';
import 'package:tailored_app/screens/catalog_bloc/catalog_event.dart';
import 'package:tailored_app/screens/catalog_bloc/catalog_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tailored_app/screens/product_details.dart';

class BrowsCatalog extends StatefulWidget {
  const BrowsCatalog({super.key});

  @override
  State<BrowsCatalog> createState() => _BrowsCatalogState();
}

class _BrowsCatalogState extends State<BrowsCatalog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller =
    AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);
    _animation = Tween<double>(begin: 0, end: 40).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    // Dispatch LoadCatalog when screen opens
    context.read<CatalogBloc>().add(LoadCatalog());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _animatedCircle(Color color, Alignment alignment) {
    return Align(
      alignment: alignment,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (_, __) => Container(
          width: 220 + _animation.value,
          height: 220 + _animation.value,
          decoration: BoxDecoration(
            color: color.withOpacity(0.4),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Catalog"),
        centerTitle: true,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          _animatedCircle(Colors.blueAccent, Alignment.topLeft),
          _animatedCircle(Colors.pinkAccent, Alignment.bottomRight),
          _animatedCircle(Colors.greenAccent, Alignment.center),

          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
            child: Container(color: Colors.white.withOpacity(0.2)),
          ),

          BlocConsumer<CatalogBloc, CatalogState>(
            listener: (context, state) {
              if (state is CatalogError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.message)),
                );
              }
            },
            builder: (context, state) {
              if (state is CatalogLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is CatalogLoaded) {
                final items = state.items;
                if (items.isEmpty) {
                  return const Center(child: Text("No catalog items found"));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 6,
                      child: ListTile(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductDetailsScreen(item: item),
                            ),
                          );
                        },
                        leading: item['image_url'] != null &&
                            item['image_url'].toString().isNotEmpty
                            ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            item['image_url'],
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                          ),
                        )
                            : const Icon(Icons.shopping_bag, size: 40),
                        title: Text(
                          item['name'] ?? "Unnamed",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        subtitle: Text(
                          "PKR ${item['price']} • Stock: ${item['available_stock']}\n${item['description'] ?? ''}",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: ElevatedButton(
                          onPressed: () {
                            // TODO: Place order logic here
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Order placed for ${item['name']}"),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text("Order"),
                        ),
                      ),
                    );
                  },
                );
              }
              return const Center(child: Text("Loading catalog..."));
            },
          ),
        ],
      ),
    );
  }
}
