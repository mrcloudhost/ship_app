import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/damage_service.dart';
import '../domain/damage_model.dart';

class DamageListScreen extends StatefulWidget {
  const DamageListScreen({super.key});

  @override
  State<DamageListScreen> createState() => _DamageListScreenState();
}

class _DamageListScreenState extends State<DamageListScreen> {
  String _department = 'DECK';
  late Future<List<DamageModel>> _damageFuture;

  @override
  void initState() {
    super.initState();
    _refreshList();
  }

  void _refreshList() {
    setState(() {
      final service = Provider.of<DamageService>(context, listen: false);
      _damageFuture = service.getDamageReports(department: _department);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Laporan Kerusakan"),
        backgroundColor: Colors.redAccent,
        foregroundColor: Colors.white,
        actions: [
          DropdownButton<String>(
            value: _department,
            dropdownColor: Colors.redAccent,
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
                _refreshList();
              }
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.push('/damage/new');
          _refreshList();
        },
        label: const Text("Lapor Kerusakan"),
        icon: const Icon(Icons.report_problem),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<DamageModel>>(
        future: _damageFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? [];

          if (items.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 60,
                    color: Colors.green,
                  ),
                  SizedBox(height: 16),
                  Text("Tidak ada kerusakan aktif. Kapal aman!"),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final isOpen = item.status == 'OPEN';

              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: isOpen ? Colors.red : Colors.green,
                    child: Icon(
                      isOpen ? Icons.warning : Icons.build,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(
                    item.componentName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(item.damageDetail),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isOpen ? Colors.red[50] : Colors.green[50],
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: isOpen ? Colors.red : Colors.green,
                              ),
                            ),
                            child: Text(
                              item.status,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isOpen ? Colors.red : Colors.green,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            item.date,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing: isOpen
                      ? IconButton(
                          icon: const Icon(
                            Icons.build_circle,
                            color: Colors.blue,
                          ), // Ganti icon jadi obeng
                          tooltip: "Lapor Perbaikan",
                          onPressed: () async {
                            // Navigasi ke Form Repair membawa ID Kerusakan
                            // Kita pakai .push() agar setelah selesai bisa refresh list otomatis
                            await context.push('/damage/repair/${item.id}');

                            // Refresh list setelah kembali agar status berubah jadi hijau
                            _refreshList();
                          },
                        )
                      : const Icon(Icons.check, color: Colors.green),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
