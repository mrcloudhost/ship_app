import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/maintenance_service.dart';
import '../domain/maintenance_model.dart';

class MaintenanceListScreen extends StatefulWidget {
  const MaintenanceListScreen({super.key});

  @override
  State<MaintenanceListScreen> createState() => _MaintenanceListScreenState();
}

class _MaintenanceListScreenState extends State<MaintenanceListScreen> {
  // Departemen bisa diganti (misal user engine hanya lihat engine)
  String _department = 'DECK';
  late Future<List<MaintenanceModel>> _logsFuture;

  @override
  void initState() {
    super.initState();
    _refreshLogs();
  }

  void _refreshLogs() {
    setState(() {
      final service = Provider.of<MaintenanceService>(context, listen: false);
      _logsFuture = service.getMaintenanceLogs(department: _department);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Laporan Perawatan"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          // Filter Departemen sederhana
          DropdownButton<String>(
            value: _department,
            dropdownColor: Colors.orange,
            icon: const Icon(Icons.filter_list, color: Colors.white),
            underline: Container(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            items: ['DECK', 'ENGINE'].map((val) {
              return DropdownMenuItem(value: val, child: Text(val));
            }).toList(),
            onChanged: (val) {
              if (val != null) {
                _department = val;
                _refreshLogs();
              }
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      // Tombol Tambah Laporan Baru
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          // Navigasi ke Form (Akan kita buat di langkah selanjutnya)
          await context.push('/maintenance/new');
          _refreshLogs(); // Refresh setelah kembali dari form
        },
        label: const Text("Buat Laporan"),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.orange,
      ),
      body: FutureBuilder<List<MaintenanceModel>>(
        future: _logsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          final logs = snapshot.data ?? [];

          if (logs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 60, color: Colors.grey),
                  SizedBox(height: 16),
                  Text("Belum ada riwayat perawatan"),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: logs.length,
            itemBuilder: (context, index) {
              final log = logs[index];
              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: log.status == 'COMPLETED'
                        ? Colors.green
                        : Colors.orange[100],
                    child: Icon(
                      log.status == 'COMPLETED'
                          ? Icons.check
                          : Icons.access_time,
                      color: log.status == 'COMPLETED'
                          ? Colors.white
                          : Colors.orange,
                    ),
                  ),
                  title: Text(
                    log.location, // Misal: "Kamar Mesin"
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        log.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 14,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            log.date,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Icon(
                            Icons.info_outline,
                            size: 14,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            log.status,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
