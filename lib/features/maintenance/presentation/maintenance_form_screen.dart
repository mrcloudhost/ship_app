import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/maintenance_service.dart';
import '../../../shared/image_input_widget.dart'; // <--- Import Widget Foto

class MaintenanceFormScreen extends StatefulWidget {
  const MaintenanceFormScreen({super.key});

  @override
  State<MaintenanceFormScreen> createState() => _MaintenanceFormScreenState();
}

class _MaintenanceFormScreenState extends State<MaintenanceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  String _department = 'DECK';
  String _location = '';
  String _description = '';
  String _spareParts = '-';
  String _quantity = '-';
  String _result = 'Baik';
  String _photoUrl = ''; // <--- Variabel Foto

  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  final TextEditingController _startController = TextEditingController();
  final TextEditingController _endController = TextEditingController();

  Future<void> _selectTime(BuildContext context, bool isStart) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startTime = picked;
          _startController.text = picked.format(context);
        } else {
          _endTime = picked;
          _endController.text = picked.format(context);
        }
      });
    }
  }

  void _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    if (_startTime == null || _endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Jam Mulai dan Selesai harus diisi")),
      );
      return;
    }

    setState(() => _isLoading = true);

    final Map<String, dynamic> data = {
      "department": _department,
      "location": _location,
      "description": _description,
      "spare_parts": _spareParts,
      "quantity": _quantity,
      "start_time": _startController.text,
      "end_time": _endController.text,
      "result": _result,
      "photo_url": _photoUrl, // <--- Kirim URL Foto
      "date": DateTime.now().toUtc().toIso8601String(),
    };

    final service = Provider.of<MaintenanceService>(context, listen: false);
    final success = await service.createLog(data);

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Laporan Perawatan Berhasil Disimpan!")),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Gagal menyimpan laporan.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Input Laporan Perawatan"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Departemen
              const Text(
                "Departemen",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('DECK'),
                      value: 'DECK',
                      groupValue: _department,
                      activeColor: Colors.orange,
                      onChanged: (val) => setState(() => _department = val!),
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('ENGINE'),
                      value: 'ENGINE',
                      groupValue: _department,
                      activeColor: Colors.orange,
                      onChanged: (val) => setState(() => _department = val!),
                    ),
                  ),
                ],
              ),
              const Divider(),

              // 2. Lokasi & Uraian
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Nama Bagian / Posisi",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
                onSaved: (val) => _location = val!,
              ),
              const SizedBox(height: 16),

              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Uraian Kerja Perawatan",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.work),
                ),
                maxLines: 3,
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
                onSaved: (val) => _description = val!,
              ),
              const SizedBox(height: 16),

              // 3. Sparepart
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      decoration: const InputDecoration(
                        labelText: "Suku Cadang",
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
                        labelText: "Jml/Satuan",
                        border: OutlineInputBorder(),
                      ),
                      onSaved: (val) => _quantity = val!.isEmpty ? '-' : val,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 4. Waktu
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _startController,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: "Jam Mulai",
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.access_time),
                      ),
                      onTap: () => _selectTime(context, true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _endController,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: "Jam Selesai",
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.access_time_filled),
                      ),
                      onTap: () => _selectTime(context, false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 5. Penilaian
              DropdownButtonFormField<String>(
                value: _result,
                decoration: const InputDecoration(
                  labelText: "Hasil Penilaian",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.assignment_turned_in),
                ),
                items: ['Baik', 'Buruk', 'Perlu Perbaikan Lanjut'].map((
                  String value,
                ) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _result = val!),
              ),
              const SizedBox(height: 24),

              // 6. Foto (BARU)
              const Text(
                "Dokumentasi Pekerjaan:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ImageInputWidget(
                onImageUploaded: (url) {
                  setState(() => _photoUrl = url);
                },
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("SIMPAN LAPORAN"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
