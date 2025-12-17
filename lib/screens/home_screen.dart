import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
class HomeScreen extends StatelessWidget {

  final user = Supabase.instance.client.auth.currentUser;
  late final emailPrefix = user?.email?.substring(0, 7) ?? "Guest";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tailor Shop"),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              // Navigate to profile/settings
              Navigator.pushNamed(context, '/profile');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome header
            Row(
              children: [
                const Text(
                  "Welcome,",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                Text(" $emailPrefix 👔",  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),)
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              "Ready to tailor your next outfit?",
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 24),

            // Quick actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _quickActionCard(
                  context,
                  icon: Icons.straighten,
                  label: "Measurements Guide/",
                  route: '/measurement_guide',
                ),
                _quickActionCard(
                  context,
                  icon: Icons.shopping_bag,
                  label: "Browse Catalog",
                  route: '/brows_catalog',
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Dress catalog preview
            const Text(
              "Popular Dresses",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 180,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 5, // replace with actual catalog length
                itemBuilder: (_, i) => _dressCard(i),
              ),
            ),
            const SizedBox(height: 24),

            // Recent orders
            const Text(
              "Recent Orders",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Column(
              children: List.generate(
                3,
                    (i) => ListTile(
                  leading: const Icon(Icons.check_circle, color: Colors.green),
                  title: Text("Order #${i + 1}"),
                  subtitle: const Text("Shirt + Pant • Completed"),
                  trailing: const Text("Dec 9"),
                ),
              ),
            ),
          ],
        ),
      ),

      // Floating action button
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/measurement_guide');
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  // Quick action card widget
  Widget _quickActionCard(BuildContext context,
      {required IconData icon, required String label, required String route}) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Container(
        width: 140,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.blueAccent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: Colors.blueAccent),
            const SizedBox(height: 12),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }

  // Dress preview card widget
  Widget _dressCard(int index) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.shopping_bag, size: 60, color: Colors.blueAccent),
          const SizedBox(height: 12),
          Text("Dress ${index + 1}",
              style: const TextStyle(fontWeight: FontWeight.w600)),
          const Text("PKR 2500",
              style: TextStyle(color: Colors.black54, fontSize: 12)),
        ],
      ),
    );
  }
}
