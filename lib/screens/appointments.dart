import 'package:flutter/material.dart';

class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Appointments")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.calendar_today),
            title: const Text("Appointment with Ali"),
            subtitle: const Text("Dec 12, 2025 • 3:00 PM"),
            trailing: ElevatedButton(
              child: const Text("Confirm"),
              onPressed: () {
                // Confirm appointment
              },
            ),
          ),
        ],
      ),
    );
  }
}
