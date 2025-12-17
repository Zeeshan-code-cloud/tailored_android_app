import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'success_screen.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> item;
  const ProductDetailsScreen({super.key, required this.item});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen>
    with SingleTickerProviderStateMixin {
  final supabase = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();

  // Form controllers
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final postalController = TextEditingController();

  String? selectedSize;
  String? selectedPayment;
  bool _isSubmitting = false;

  // Background animation
  late final AnimationController _bgController;
  late final Animation<double> _bgAnimation;

  @override
  void initState() {
    super.initState();
    _bgController =
    AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);
    _bgAnimation = Tween<double>(begin: 0, end: 40).animate(
      CurvedAnimation(parent: _bgController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _bgController.dispose();
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    postalController.dispose();
    super.dispose();
  }

  Widget _animatedCircle(Color color, Alignment alignment) {
    return Align(
      alignment: alignment,
      child: AnimatedBuilder(
        animation: _bgAnimation,
        builder: (_, __) => Container(
          width: 220 + _bgAnimation.value,
          height: 220 + _bgAnimation.value,
          decoration: BoxDecoration(
            color: color.withOpacity(0.28),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  /// Place order with safe stock decrement:
  /// 1) Try to decrement stock atomically by updating where available_stock > 0.
  /// 2) If decrement succeeded (row returned), insert order.
  /// 3) If decrement failed, show out-of-stock error.
  Future<void> _placeOrder() async {
    if (_isSubmitting) return;

    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid || selectedSize == null || selectedPayment == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields")),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final catalogId = widget.item['id'];
    try {

      final latest_stock = await Supabase.instance.client.from("catalog").select(
        "available_stock").eq("id", catalogId).maybeSingle();
      final current_stock = latest_stock!["available_stock"];

      if(current_stock <= 0){
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text("sorry this item out of stock")));
     setState(() {
       _isSubmitting = false;
     });
      }



      // 2) Insert order record
      final user = supabase.auth.currentUser;
      await supabase.from('order').insert({
        'user_id': user?.id,
        'catalog_id': catalogId,
        'full_name': nameController.text.trim(),
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
        'size': selectedSize,
        'address': addressController.text.trim(),
        'postal_code': postalController.text.trim(),
        'payment_type': selectedPayment,
        'quantity': 1,
        'status': 'pending',
        'created_at': DateTime.now().toIso8601String(),
        "product_name" : widget.item["name"] ?? "",
        "product_price" : widget.item["price"] ?? "",
        "product_image" : widget.item["image_url"] ?? "",
        "product_instock" : widget.item["available_stock"] ?? ""
      });

      if (!mounted) return;

      // Navigate to success screen (replace current route)
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SuccessScreen()),
      );
    } catch (e) {
      // If order insertion fails, attempt to restore stock (best-effort)
      try {
        await supabase
            .from('catalog')
            .update({'available_stock': (widget.item['available_stock'] ?? 0)})
            .eq('id', catalogId);
      } catch (_) {}
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to place order: $e")),
        );
        print(e.toString());
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Widget _buildHeader(Map<String, dynamic> item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hero image with rounded corners and fallback
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              item['image_url'] ?? '',
              height: 260,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 260,
                color: Colors.grey.shade200,
                child: const Icon(Icons.broken_image, size: 64, color: Colors.black26),
              ),
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return SizedBox(
                  height: 260,
                  child: Center(
                    child: CircularProgressIndicator(value: progress.expectedTotalBytes != null
                        ? progress.cumulativeBytesLoaded / (progress.expectedTotalBytes ?? 1)
                        : null),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                item['name'] ?? 'Unnamed',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 12),
            Chip(
              backgroundColor: Colors.white.withOpacity(0.9),
              label: Text(
                "PKR ${item['price'] ?? '—'}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(Icons.inventory_2, size: 16, color: Colors.black54),
            const SizedBox(width: 6),
            Text(
              "Stock: ${item['available_stock'] ?? 0}",
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(width: 12),
            if ((item['available_stock'] ?? 0) <= 5)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text("Low stock", style: TextStyle(color: Colors.orange)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          item['description'] ?? '',
          style: const TextStyle(fontSize: 15, color: Colors.black87, height: 1.4),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Scaffold(
      appBar: AppBar(
        title: Text(item['name'] ?? "Product"),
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
            child: Container(color: Colors.white.withOpacity(0.18)),
          ),

          // Content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(item),
                    const SizedBox(height: 20),
                    const Divider(height: 32),

                    // Order form fields
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: "Full name",
                        hintText: "e.g. Ali Khan",
                        prefixIcon: Icon(Icons.person),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) => v == null || v.trim().isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: emailController,
                      decoration: const InputDecoration(
                        labelText: "Email",
                        hintText: "you@example.com",
                        prefixIcon: Icon(Icons.email),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: (v) => v == null || v.trim().isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: phoneController,
                      decoration: const InputDecoration(
                        labelText: "Phone number",
                        hintText: "03xx-xxxxxxx",
                        prefixIcon: Icon(Icons.phone),
                      ),
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      validator: (v) => v == null || v.trim().isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 12),

                    // Size selector (segmented style)
                    InputDecorator(
                      decoration: const InputDecoration(labelText: "Size"),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: ["Small", "Medium", "Large"].map((s) {
                          final selected = selectedSize == s;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: OutlinedButton(
                                onPressed: () => setState(() => selectedSize = s),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: selected ? Colors.blueAccent : null,
                                  foregroundColor: selected ? Colors.white : Colors.black87,
                                  side: BorderSide(color: selected ? Colors.blueAccent : Colors.grey.shade300),
                                ),
                                child: Text(s),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    if (selectedSize == null)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text("Please select a size", style: TextStyle(color: Colors.redAccent, fontSize: 12)),
                      ),

                    const SizedBox(height: 12),
                    TextFormField(
                      controller: addressController,
                      decoration: const InputDecoration(
                        labelText: "Street address",
                        prefixIcon: Icon(Icons.location_on),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) => v == null || v.trim().isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: postalController,
                      decoration: const InputDecoration(
                        labelText: "Postal code",
                        prefixIcon: Icon(Icons.local_post_office),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) => v == null || v.trim().isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 16),

                    // Payment type radio buttons
                    InputDecorator(
                      decoration: const InputDecoration(labelText: "Payment type"),
                      child: Column(
                        children: [
                          RadioListTile<String>(
                            value: "Cash on Delivery",
                            groupValue: selectedPayment,
                            title: const Text("Cash on Delivery"),
                            onChanged: (v) => setState(() => selectedPayment = v),
                          ),
                          RadioListTile<String>(
                            value: "Easypaisa",
                            groupValue: selectedPayment,
                            title: const Text("Easypaisa"),
                            onChanged: (v) => setState(() => selectedPayment = v),
                          ),
                        ],
                      ),
                    ),
                    if (selectedPayment == null)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text("Please select a payment type", style: TextStyle(color: Colors.redAccent, fontSize: 12)),
                      ),

                    const SizedBox(height: 20),

                    // Confirm button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _placeOrder,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Text("Confirm Order", style: TextStyle(fontSize: 16)),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
