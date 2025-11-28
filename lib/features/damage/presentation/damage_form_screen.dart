import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/damage_service.dart';
import '../../../shared/image_input_widget.dart'; // <--- Import Widget Foto

class DamageFormScreen extends StatefulWidget {
  const DamageFormScreen({super.key});

  @override
  State<DamageFormScreen> createState() => _DamageFormScreenState();
}

class _DamageFormScreenState extends State<DamageFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  String _department = 'DECK';
  String _componentName = '';
  String _damageDetail = '';
  String _actionTaken = '';
  String _followUp = '';
  String _photoUrl = ''; // Variabel URL Foto

  void _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);

    final data = {
      "department": _department,
      "component_name": _componentName,
      "damage_detail": _damageDetail,
      "action_taken": _actionTaken,
      "follow_up": _followUp,
      "photo_url": _photoUrl, // <--- Masukkan URL Foto ke Payload
      "status": "OPEN",
      // Penting: Format Tanggal UTC
      "date": DateTime.now().toUtc().toIso8601String(),
    };

    final service = Provider.of<DamageService>(context, listen: false);
    final success = await service.createDamageReport(data);

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Laporan Kerusakan Terkirim!")),
      );
      context.pop();
    } else if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Gagal mengirim laporan.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Input Kerusakan (CNM-040)"),
        backgroundColor: Colors.redAccent,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Departemen
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _department,
                    isExpanded: true,
                    items: ['DECK', 'ENGINE']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) => setState(() => _department = val!),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Nama Bagian / Komponen",
                  hintText: "Contoh: Radar No. 1 / Pompa Ballast",
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
                onSaved: (val) => _componentName = val!,
              ),
              const SizedBox(height: 16),

              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Uraian Kerusakan",
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
                onSaved: (val) => _damageDetail = val!,
              ),
              const SizedBox(height: 16),

              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Usaha Penanggulangan Sementara",
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
                onSaved: (val) => _actionTaken = val ?? '-',
              ),
              const SizedBox(height: 16),

              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Tindak Lanjut (Follow Up)",
                  hintText: "Contoh: Perlu sparepart dari darat",
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
                onSaved: (val) => _followUp = val ?? '-',
              ),
              const SizedBox(height: 16),

              // --- WIDGET UPLOAD FOTO (BARU) ---
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Bukti Foto (Wajib jika ada):",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),
              ImageInputWidget(
                onImageUploaded: (url) {
                  // Callback: Saat upload sukses, simpan URL-nya
                  setState(() {
                    _photoUrl = url;
                  });
                },
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _handleSubmit,
                  icon: const Icon(Icons.warning_amber_rounded),
                  label: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("LAPORKAN BAHAYA"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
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
