import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OperationalMenuScreen extends StatelessWidget {
  const OperationalMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Operasional Kapal"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildCard(
              context,
              "Voyage Plan (CNM-024)",
              "Rencana Pelayaran & Waypoints",
              Icons.map,
              '/operation/voyage',
            ),
            const SizedBox(height: 16),
            _buildCard(
              context,
              "Bunker Report (CNM-043)",
              "Laporan Pengisian BBM",
              Icons.local_gas_station,
              '/operation/bunker',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    String route,
  ) {
    return Card(
      elevation: 4,
      child: ListTile(
        contentPadding: const EdgeInsets.all(20),
        leading: CircleAvatar(
          backgroundColor: Colors.teal.withOpacity(0.1),
          child: Icon(icon, color: Colors.teal),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          context.push(route);
        },
      ),
    );
  }
}
