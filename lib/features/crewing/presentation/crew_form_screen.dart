import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../data/crew_service.dart';

class CrewFormScreen extends StatefulWidget {
  const CrewFormScreen({super.key});

  @override
  State<CrewFormScreen> createState() => _CrewFormScreenState();
}

class _CrewFormScreenState extends State<CrewFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Data Biodata
  String _fullName = '';
  String _rank = 'Kelasi'; // Default
  String _seamanBook = '';
  String _passport = '';
  String _nationality = 'Indonesia';
  String _birthPlace = '';
  DateTime _birthDate = DateTime(1990, 1, 1);
  String _address = '';
  String _phone = '';

  final _dobController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _dobController.text = DateFormat('yyyy-MM-dd').format(_birthDate);
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _birthDate = picked;
        _dobController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  void _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);

    final data = {
      "full_name": _fullName,
      "rank": _rank,
      "seaman_book_no": _seamanBook,
      "passport_no": _passport,
      "nationality": _nationality,
      "birth_place": _birthPlace,
      "birth_date": _birthDate.toUtc().toIso8601String(),
      "address": _address,
      "phone": _phone,
      "status": "ACTIVE", // Default aktif saat didaftarkan
      "current_vessel": "KM. PUTRA WAJO", // Bisa dibuat dinamis nanti
    };

    final service = Provider.of<CrewService>(context, listen: false);
    final success = await service.addCrew(data);

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Data Kru Berhasil Ditambahkan!")),
      );
      context.pop(); // Kembali ke List
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Gagal menyimpan data.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    // List Jabatan di Kapal
    final ranks = [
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

    return Scaffold(
      appBar: AppBar(
        title: const Text("Tambah Kru Baru"),
        backgroundColor: Colors.indigo,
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
                  labelText: "Nama Lengkap",
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                onSaved: (v) => _fullName = v!,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _rank,
                decoration: const InputDecoration(
                  labelText: "Jabatan / Pangkat",
                  border: OutlineInputBorder(),
                ),
                items: ranks
                    .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                    .toList(),
                onChanged: (v) => setState(() => _rank = v!),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      decoration: const InputDecoration(
                        labelText: "No. Buku Pelaut",
                        border: OutlineInputBorder(),
                      ),
                      onSaved: (v) => _seamanBook = v!,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      decoration: const InputDecoration(
                        labelText: "No. Paspor",
                        border: OutlineInputBorder(),
                      ),
                      onSaved: (v) => _passport = v!,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      decoration: const InputDecoration(
                        labelText: "Tempat Lahir",
                        border: OutlineInputBorder(),
                      ),
                      onSaved: (v) => _birthPlace = v!,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _dobController,
                      decoration: const InputDecoration(
                        labelText: "Tgl Lahir",
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      readOnly: true,
                      onTap: _selectDate,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Alamat Rumah",
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
                onSaved: (v) => _address = v!,
              ),
              const SizedBox(height: 16),

              TextFormField(
                decoration: const InputDecoration(
                  labelText: "No. HP / Telepon",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                onSaved: (v) => _phone = v!,
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _handleSubmit,
                  icon: const Icon(Icons.person_add),
                  label: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("SIMPAN DATA KRU"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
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
