import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../data/certificate_service.dart';
import '../../../shared/image_input_widget.dart'; // Widget Foto yang kita buat sebelumnya

class CertificateFormScreen extends StatefulWidget {
  const CertificateFormScreen({super.key});

  @override
  State<CertificateFormScreen> createState() => _CertificateFormScreenState();
}

class _CertificateFormScreenState extends State<CertificateFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  String _name = '';
  String _number = '';
  String _issuedBy = '';
  String _photoUrl = '';

  DateTime _issueDate = DateTime.now();
  DateTime _expiryDate = DateTime.now().add(
    const Duration(days: 365),
  ); // Default 1 thn

  final _issueCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _issueCtrl.text = DateFormat('yyyy-MM-dd').format(_issueDate);
    _expiryCtrl.text = DateFormat('yyyy-MM-dd').format(_expiryDate);
  }

  Future<void> _selectDate(bool isExpiry) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isExpiry ? _expiryDate : _issueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2040),
    );
    if (picked != null) {
      setState(() {
        if (isExpiry) {
          _expiryDate = picked;
          _expiryCtrl.text = DateFormat('yyyy-MM-dd').format(picked);
        } else {
          _issueDate = picked;
          _issueCtrl.text = DateFormat('yyyy-MM-dd').format(picked);
        }
      });
    }
  }

  void _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);

    final data = {
      "name": _name,
      "number": _number,
      "issued_by": _issuedBy,
      "issue_date": _issueDate.toUtc().toIso8601String(),
      "expiry_date": _expiryDate.toUtc().toIso8601String(),
      "photo_url": _photoUrl,
      "warning_days": 60, // Default warning 2 bulan
    };

    final service = Provider.of<CertificateService>(context, listen: false);
    final success = await service.createCertificate(data);

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Sertifikat Berhasil Disimpan!")),
      );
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
        title: const Text("Tambah Sertifikat"),
        backgroundColor: Colors.cyan[800],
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
                  labelText: "Nama Sertifikat (ex: IOPP)",
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                onSaved: (v) => _name = v!,
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Nomor Sertifikat",
                  border: OutlineInputBorder(),
                ),
                onSaved: (v) => _number = v!,
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Diterbitkan Oleh (ex: BKI)",
                  border: OutlineInputBorder(),
                ),
                onSaved: (v) => _issuedBy = v!,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _issueCtrl,
                      decoration: const InputDecoration(
                        labelText: "Tgl Terbit",
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      readOnly: true,
                      onTap: () => _selectDate(false),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _expiryCtrl,
                      decoration: const InputDecoration(
                        labelText: "Tgl Expired",
                        suffixIcon: Icon(Icons.event_busy, color: Colors.red),
                      ),
                      readOnly: true,
                      onTap: () => _selectDate(true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              const Text(
                "Foto Sertifikat:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ImageInputWidget(
                onImageUploaded: (url) => setState(() => _photoUrl = url),
              ),

              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _handleSubmit,
                  icon: const Icon(Icons.save),
                  label: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("SIMPAN DATA"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyan[800],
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
