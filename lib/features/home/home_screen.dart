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
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          "WeFleet",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
            letterSpacing: -0.5,
          ),
        ),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.logout, color: Colors.black, size: 20),
            ),
            onPressed: _handleLogout,
            tooltip: "Keluar",
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Sambutan
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        size: 32,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Selamat Datang",
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _userRole,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              const Text(
                "Menu Utama",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 16),

              // Grid Menu
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.0,
                children: [
                  _buildMenuCard(
                    context,
                    title: "Perawatan",
                    icon: Icons.build_circle_outlined,
                    route: "/maintenance",
                  ),
                  _buildMenuCard(
                    context,
                    title: "Kerusakan",
                    icon: Icons.warning_amber_rounded,
                    route: "/damage",
                  ),
                  _buildMenuCard(
                    context,
                    title: "Permintaan Barang",
                    icon: Icons.inventory_2_outlined,
                    route: "/supply",
                  ),
                  _buildMenuCard(
                    context,
                    title: "Ijin Kerja",
                    icon: Icons.health_and_safety_outlined,
                    route: "/safety",
                  ),
                  _buildMenuCard(
                    context,
                    title: "Inspeksi 3 Bulanan",
                    icon: Icons.fact_check_outlined,
                    route: "/inspection",
                  ),
                  _buildMenuCard(
                    context,
                    title: "Operasional & BBM",
                    icon: Icons.directions_boat_outlined,
                    route: "/operation",
                  ),
                  _buildMenuCard(
                    context,
                    title: "Manajemen Kru",
                    icon: Icons.groups_outlined,
                    route: "/crew",
                  ),
                  _buildMenuCard(
                    context,
                    title: "Laporan Insiden",
                    icon: Icons.emergency_outlined,
                    route: "/incident",
                  ),
                  _buildMenuCard(
                    context,
                    title: "Garbage Record",
                    icon: Icons.delete_outline,
                    route: "/garbage",
                  ),
                  _buildMenuCard(
                    context,
                    title: "Harian Dek",
                    icon: Icons.playlist_add_check,
                    route: "/daily-check",
                  ),
                  _buildMenuCard(
                    context,
                    title: "Latihan Darurat",
                    icon: Icons.run_circle_outlined,
                    route: "/drill/new",
                  ),
                  _buildMenuCard(
                    context,
                    title: "Sertifikat & Survey",
                    icon: Icons.card_membership_outlined,
                    route: "/certificate",
                  ),
                  _buildMenuCard(
                    context,
                    title: "Persetujuan",
                    icon: Icons.approval_outlined,
                    route: "/approval",
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String route,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey[200]!, width: 1),
      ),
      color: Colors.white,
      child: InkWell(
        onTap: () {
          if (route.isNotEmpty) {
            context.push(route);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Fitur $title akan segera hadir!"),
                backgroundColor: Colors.grey[900],
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, size: 28, color: Colors.black),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: Colors.black,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
