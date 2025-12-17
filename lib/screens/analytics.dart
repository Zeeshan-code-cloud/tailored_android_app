import 'package:flutter/material.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Analytics")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Sales Overview",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            // Placeholder chart widget
            Container(
              height: 200,
              width: double.infinity,
              color: Colors.blueAccent.withOpacity(0.1),
              child: const Center(child: Text("Chart Placeholder")),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.star),
              title: const Text("Most Popular Dress"),
              subtitle: const Text("Blue Kurta"),
            ),
          ],
        ),
      ),
    );
  }
}
