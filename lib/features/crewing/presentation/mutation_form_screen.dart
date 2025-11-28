import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/crew_service.dart';

class MutationFormScreen extends StatefulWidget {
  final int crewId;
  final String crewName;

  const MutationFormScreen({
    super.key,
    required this.crewId,
    required this.crewName,
  });

  @override
  State<MutationFormScreen> createState() => _MutationFormScreenState();
}

class _MutationFormScreenState extends State<MutationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  String _vesselName = 'KM. PUTRA WAJO';
  String _rank = 'Kelasi';

  final List<String> _ranks = [
    'Nakhoda',
    'Mualim I',
    'Mualim II',
    'KKM',
    'Masinis I',
    'Masinis II',
    'Bosun',
    'Juru Mudi',
    'Oiler',
    'Kelasi',
    'Koki',
  ];

  void _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);

    final service = Provider.of<CrewService>(context, listen: false);
    final success = await service.signOnCrew(widget.crewId, _vesselName, _rank);

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Mutasi (Sign-On) Berhasil!")),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Gagal memproses mutasi.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mutasi Kru (Sign-On)"),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Info Kru
              Card(
                color: Colors.blue[50],
                child: ListTile(
                  leading: const Icon(
                    Icons.person,
                    size: 40,
                    color: Colors.blue,
                  ),
                  title: Text(
                    widget.crewName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text("ID: #${widget.crewId}"),
                ),
              ),
              const SizedBox(height: 24),

              TextFormField(
                initialValue: _vesselName,
                decoration: const InputDecoration(
                  labelText: "Kapal Tujuan",
                  border: OutlineInputBorder(),
                ),
                onSaved: (v) => _vesselName = v!,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _rank,
                decoration: const InputDecoration(
                  labelText: "Jabatan Baru",
                  border: OutlineInputBorder(),
                ),
                items: _ranks
                    .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                    .toList(),
                onChanged: (v) => setState(() => _rank = v!),
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _handleSubmit,
                  icon: const Icon(Icons.login),
                  label: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("PROSES SIGN-ON"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[800],
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
