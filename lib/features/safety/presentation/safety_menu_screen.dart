import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SafetyMenuScreen extends StatelessWidget {
  const SafetyMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Menu Keselamatan (K3)"),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildSafetyCard(
              context,
              title: "Hot Work Permit",
              subtitle: "Ijin Kerja Panas (Las/Gerinda)",
              icon: Icons.local_fire_department,
              color: Colors.orange,
              route: '/safety/hot-work',
            ),
            const SizedBox(height: 16),
            _buildSafetyCard(
              context,
              title: "Enclosed Space Entry",
              subtitle: "Ijin Masuk Ruang Tertutup/Tangki",
              icon: Icons.waves,
              color: Colors.indigo,
              route: '/safety/enclosed-space',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSafetyCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String route,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(20),
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          radius: 30,
          child: Icon(icon, size: 32, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () => context.push(route),
      ),
    );
  }
}
