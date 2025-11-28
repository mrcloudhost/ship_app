import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/approval_service.dart';
import '../../maintenance/data/maintenance_service.dart';

class ApprovalScreen extends StatefulWidget {
  const ApprovalScreen({super.key});

  @override
  State<ApprovalScreen> createState() => _ApprovalScreenState();
}

class _ApprovalScreenState extends State<ApprovalScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;

  // Data List
  List<dynamic> _pendingSupply = [];
  List<dynamic> _pendingMaintenance = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final approvalService = Provider.of<ApprovalService>(
      context,
      listen: false,
    );
    final maintService = Provider.of<MaintenanceService>(
      context,
      listen: false,
    );

    // 1. Ambil Supply (Filter manual status DRAFT)
    // Catatan: Anda mungkin perlu update backend endpoint GET /supply agar support return data
    // Jika belum ada, gunakan mock atau pastikan backend sudah return list.
    // Asumsi: Backend sudah return list.
    final supplyRaw = await approvalService.getPendingSupply();
    _pendingSupply = supplyRaw.where((e) => e['status'] == 'DRAFT').toList();

    // 2. Ambil Maintenance (Filter manual status DRAFT)
    // Kita pakai service maintenance yg sudah ada, tapi ambil raw json-nya
    // (Anda mungkin perlu modifikasi service maintenance agar return raw Map atau pakai model)
    // Untuk cepatnya, kita pakai logic sederhana:
    final maintList = await maintService.getMaintenanceLogs();
    _pendingMaintenance = maintList.where((e) => e.status == 'DRAFT').toList();

    setState(() => _isLoading = false);
  }

  Future<void> _approveItem(int id, String type) async {
    final service = Provider.of<ApprovalService>(context, listen: false);
    bool success = false;

    if (type == 'SUPPLY') {
      success = await service.approveSupply(id);
    } else {
      success = await service.approveMaintenance(id);
    }

    if (success && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Berhasil Disetujui!")));
      _loadData(); // Refresh list
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Persetujuan (Approval)"),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: "Permintaan Barang"),
            Tab(text: "Laporan Perawatan"),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                // TAB 1: SUPPLY
                _buildList(_pendingSupply, 'SUPPLY'),
                // TAB 2: MAINTENANCE
                _buildList(_pendingMaintenance, 'MAINTENANCE'),
              ],
            ),
    );
  }

  Widget _buildList(List items, String type) {
    if (items.isEmpty) {
      return const Center(
        child: Text("Tidak ada item yang menunggu persetujuan."),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        // Handle perbedaan struktur data antara Supply (Map) dan Maintenance (Model Object)
        String title = '';
        String subtitle = '';
        int id = 0;

        if (type == 'SUPPLY') {
          id = item['id'];
          title = "Dept: ${item['department']}";
          // subtitle = "${item['items'].length} Barang diminta"; // Jika item['items'] ada
          subtitle = "Permintaan Barang (CNM-080)";
        } else {
          // MaintenanceModel
          id = item.id;
          title = item.location;
          subtitle = item.description;
        }

        return Card(
          child: ListTile(
            leading: const Icon(Icons.pending_actions, color: Colors.orange),
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(subtitle),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () => _approveItem(id, type),
              child: const Text(
                "APPROVE",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        );
      },
    );
  }
}
