import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/crew_service.dart';

class CrewListScreen extends StatefulWidget {
  const CrewListScreen({super.key});

  @override
  State<CrewListScreen> createState() => _CrewListScreenState();
}

class _CrewListScreenState extends State<CrewListScreen> {
  late Future<List<Map<String, dynamic>>> _crewFuture;

  @override
  void initState() {
    super.initState();
    _refreshList();
  }

  void _refreshList() {
    setState(() {
      final service = Provider.of<CrewService>(context, listen: false);
      _crewFuture = service.getCrewList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Kru (Crew List)"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await context.push('/crew/new');
          _refreshList(); // Refresh setelah tambah data
        },
        backgroundColor: Colors.indigo,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _crewFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snapshot.data ?? [];

          if (list.isEmpty) {
            return const Center(child: Text("Belum ada data kru."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final crew = list[index];
              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.indigo[100],
                    child: Text(
                      (crew['full_name'] as String)[0].toUpperCase(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                  ),
                  title: Text(
                    crew['full_name'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "${crew['rank']}  •  ${crew['seaman_book_no']}",
                  ),
                  // MENU AKSI (Mutasi & Penilaian)
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'mutasi') {
                        // Buka Form Mutasi
                        context.push(
                          '/crew/mutation/${crew['id']}?name=${crew['full_name']}',
                        );
                      } else if (value == 'nilai') {
                        // Buka Form Penilaian
                        context.push(
                          '/crew/appraisal/${crew['id']}?name=${crew['full_name']}',
                        );
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'mutasi',
                        child: Row(
                          children: [
                            Icon(Icons.login, color: Colors.blue),
                            SizedBox(width: 8),
                            Text("Sign On (Mutasi)"),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'nilai',
                        child: Row(
                          children: [
                            Icon(Icons.star, color: Colors.orange),
                            SizedBox(width: 8),
                            Text("Penilaian (Appraisal)"),
                          ],
                        ),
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
