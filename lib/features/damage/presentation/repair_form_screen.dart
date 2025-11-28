import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/damage_service.dart';

class RepairFormScreen extends StatefulWidget {
  final int damageId; // ID Kerusakan yang akan diperbaiki

  const RepairFormScreen({super.key, required this.damageId});

  @override
  State<RepairFormScreen> createState() => _RepairFormScreenState();
}

class _RepairFormScreenState extends State<RepairFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Field Data CNM-041
  String _workDescription = '';
  String _spareParts = '-';
  String _partNumber = '-';
  String _quantity = '-';
  String _result = 'Baik / Normal';

  void _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);

    final data = {
      "damage_report_id": widget.damageId, // PENTING: Link ke kerusakan
      "work_description": _workDescription,
      "spare_parts": _spareParts,
      "part_number": _partNumber,
      "quantity": _quantity,
      "result": _result,
      // Jangan lupa .toUtc() agar tidak Error 400
      "date": DateTime.now().toUtc().toIso8601String(),
    };

    final service = Provider.of<DamageService>(context, listen: false);
    final success = await service.createRepairReport(data);

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Perbaikan Selesai! Status diperbarui.")),
      );
      context.pop(); // Kembali ke List
    } else if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Gagal menyimpan data.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Form Perbaikan (CNM-041)"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                color: Colors.grey[200],
                width: double.infinity,
                child: Text(
                  "Memperbaiki Kerusakan ID: #${widget.damageId}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Uraian Kerja Perbaikan",
                  hintText: "Jelaskan langkah perbaikan...",
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
                onSaved: (val) => _workDescription = val!,
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      decoration: const InputDecoration(
                        labelText: "Suku Cadang Digunakan",
                        border: OutlineInputBorder(),
                      ),
                      onSaved: (val) => _spareParts = val!.isEmpty ? '-' : val,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 1,
                    child: TextFormField(
                      decoration: const InputDecoration(
                        labelText: "Part No.",
                        border: OutlineInputBorder(),
                      ),
                      onSaved: (val) => _partNumber = val!.isEmpty ? '-' : val,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Jumlah & Satuan (ex: 2 Pcs)",
                  border: OutlineInputBorder(),
                ),
                onSaved: (val) => _quantity = val!.isEmpty ? '-' : val,
              ),
              const SizedBox(height: 16),

              TextFormField(
                initialValue: "Baik / Siap Operasi",
                decoration: const InputDecoration(
                  labelText: "Hasil Perbaikan",
                  border: OutlineInputBorder(),
                ),
                onSaved: (val) => _result = val!,
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _handleSubmit,
                  icon: const Icon(Icons.check_circle),
                  label: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("SELESAI PERBAIKAN"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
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
