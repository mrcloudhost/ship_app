import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../auth/data/auth_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _userRole = "Loading...";
  final _storage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  // Ambil data role dari storage (atau decode JWT nanti)
  Future<void> _loadUserInfo() async {
    // Sementara kita hardcode atau ambil dari login response jika disimpan
    // Idealnya decode JWT token disini untuk dapat "role" dan "username"
    // Untuk sekarang simulasi saja:
    setState(() {
      _userRole = "Captain"; // Nanti kita buat dinamis
    });
  }

  void _handleLogout() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    await authService.logout();
    if (mounted) {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Dashboard Kapal",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.blue[900],
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _handleLogout,
            tooltip: "Keluar",
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Sambutan
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blueAccent,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 30,
                    child: Icon(Icons.person, size: 35, color: Colors.blue),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Selamat Datang,",
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      Text(
                        "Role: $_userRole",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "Menu Utama",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Grid Menu
            Expanded(
              child: GridView.count(
                crossAxisCount: 2, // 2 Kolom
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.1, // Agar kotak agak lebar
                children: [
                  _buildMenuCard(
                    context,
                    title: "Perawatan",
                    icon: Icons.build_circle,
                    color: Colors.orange,
                    route: "/maintenance", // CNM-039
                  ),
                  _buildMenuCard(
                    context,
                    title: "Kerusakan",
                    icon: Icons.warning_amber_rounded,
                    color: Colors.redAccent,
                    route: "/damage", // CNM-040 & 041
                  ),
                  _buildMenuCard(
                    context,
                    title: "Permintaan Barang",
                    icon: Icons.inventory_2,
                    color: Colors.green,
                    route: "/supply", // CNM-080
                  ),
                  _buildMenuCard(
                    context,
                    title: "Ijin Kerja (Safety)",
                    icon: Icons.health_and_safety,
                    color: Colors.blue,
                    route: "/safety", // CNM-042 & 047
                  ),
                  _buildMenuCard(
                    context,
                    title: "Inspeksi 3 Bulanan",
                    icon: Icons.fact_check,
                    color: Colors.purple,
                    route: "/inspection", // CNM-020/021
                  ),
                  _buildMenuCard(
                    context,
                    title: "Operasional & BBM",
                    icon: Icons.directions_boat_filled,
                    color: Colors.teal,
                    route: "/operation", // CNM-024 Voyage & Bunker
                  ),
                  _buildMenuCard(
                    context,
                    title: "Manajemen Kru",
                    icon: Icons.groups,
                    color: Colors.indigo,
                    route: "/crew", // CNM-034/036
                  ),
                  _buildMenuCard(
                    context,
                    title: "Laporan Insiden",
                    icon: Icons.emergency,
                    color: Colors.red[900]!,
                    route: "/incident", // CNM-002
                  ),
                  _buildMenuCard(
                    context,
                    title: "Garbage Record",
                    icon: Icons.delete,
                    color: Colors.brown,
                    route: "/garbage",
                  ),
                  _buildMenuCard(
                    context,
                    title: "Harian Dek",
                    icon: Icons.playlist_add_check,
                    color: Colors.blueAccent,
                    route: "/daily-check",
                  ),
                  _buildMenuCard(
                    context,
                    title: "Latihan Darurat", // Drill
                    icon: Icons.run_circle,
                    color: Colors.deepOrange,
                    route: "/drill/new", // <-- Arahkan ke form baru
                  ),

                  _buildMenuCard(
                    context,
                    title: "Persetujuan (Master)",
                    icon: Icons.approval,
                    color: Colors.amber[800]!, // Warna Emas/Amber biar beda
                    route: "/approval", // <--- Rute ke halaman ApprovalScreen
                  ),

                  _buildMenuCard(
                    context,
                    title: "Sertifikat & Survey",
                    icon: Icons.card_membership,
                    color: Colors.cyan[800]!,
                    route: "/certificate",
                  ),

                  _buildMenuCard(
                    context,
                    title: "Persetujuan (Master)",
                    icon: Icons.approval,
                    color: Colors.amber[800]!, // Warna Emas/Amber biar beda
                    route: "/approval", // <--- Rute ke halaman ApprovalScreen
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required String route,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          // Jika route ada isinya, pindah halaman. Jika tidak, tampilkan pesan.
          if (route.isNotEmpty) {
            context.push(route);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Fitur $title akan segera hadir!")),
            );
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.1),
              radius: 30,
              child: Icon(icon, size: 30, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
