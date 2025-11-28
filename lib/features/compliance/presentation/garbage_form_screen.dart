import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/compliance_service.dart';

class GarbageFormScreen extends StatefulWidget {
  const GarbageFormScreen({super.key});

  @override
  State<GarbageFormScreen> createState() => _GarbageFormScreenState();
}

class _GarbageFormScreenState extends State<GarbageFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  String _location = '';
  String _category = 'A'; // Plastik
  String _action = 'DISCHARGE_TO_PORT'; // Buang ke darat
  double _amount = 0;
  String _remarks = '';

  void _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);

    final data = {
      "date": DateTime.now().toUtc().toIso8601String(),
      "location": _location,
      "waste_category": _category,
      "action": _action,
      "amount": _amount,
      "remarks": _remarks,
    };

    final service = Provider.of<ComplianceService>(context, listen: false);
    final success = await service.logGarbage(data);

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Log Sampah Tersimpan!")));
      context.pop();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Gagal menyimpan.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Garbage Record (CNM-052)"),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Posisi / Pelabuhan",
                  border: OutlineInputBorder(),
                ),
                onSaved: (v) => _location = v!,
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(
                  labelText: "Kategori Sampah",
                  border: OutlineInputBorder(),
                ),
                items:
                    [
                          {'val': 'A', 'label': 'A - Plastik'},
                          {'val': 'B', 'label': 'B - Sisa Makanan'},
                          {'val': 'C', 'label': 'C - Sampah Domestik'},
                          {'val': 'D', 'label': 'D - Minyak Goreng'},
                          {'val': 'E', 'label': 'E - Abu Insinerator'},
                        ]
                        .map(
                          (e) => DropdownMenuItem(
                            value: e['val'],
                            child: Text(e['label']!),
                          ),
                        )
                        .toList(),
                onChanged: (v) => setState(() => _category = v!),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _action,
                decoration: const InputDecoration(
                  labelText: "Tindakan",
                  border: OutlineInputBorder(),
                ),
                items:
                    [
                          {
                            'val': 'DISCHARGE_TO_PORT',
                            'label': 'Buang ke Fasilitas Darat',
                          },
                          {
                            'val': 'DISCHARGE_TO_SEA',
                            'label': 'Buang ke Laut (Legal Only)',
                          },
                          {
                            'val': 'INCINERATED',
                            'label': 'Dibakar (Incinerator)',
                          },
                        ]
                        .map(
                          (e) => DropdownMenuItem(
                            value: e['val'],
                            child: Text(e['label']!),
                          ),
                        )
                        .toList(),
                onChanged: (v) => setState(() => _action = v!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Jumlah (m3)",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onSaved: (v) => _amount = double.tryParse(v ?? '0') ?? 0,
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Keterangan Tambahan",
                  border: OutlineInputBorder(),
                ),
                onSaved: (v) => _remarks = v ?? '-',
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _handleSubmit,
                  icon: const Icon(Icons.delete_outline),
                  label: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("SIMPAN LOG SAMPAH"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.brown,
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
