import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/operational_service.dart';

class BunkerFormScreen extends StatefulWidget {
  const BunkerFormScreen({super.key});

  @override
  State<BunkerFormScreen> createState() => _BunkerFormScreenState();
}

class _BunkerFormScreenState extends State<BunkerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Header Data
  String _location = '';

  // FIX: Initial value must match exactly one item in the list below
  String _bunkerType = 'HSD (Solar)';

  double _qtyRequested = 0;
  double _qtyReceived = 0;

  // Checklist Items (Sesuai CNM-043)
  final Map<String, bool> _checklist = {
    'Rencana pengisian sudah dibahas (Pre-bunker conference)?': false,
    'Komunikasi Darat/Tongkang & Kapal dites?': false,
    'Scupper (lubang buang air) di dek sudah ditutup rapat?': false,
    'Pipa ventilasi tangki bebas/terbuka?': false,
    'Alat pemadam api siap di lokasi manifold?': false,
    'Peralatan SOPEP (Serbuk gergaji/Majun) siap?': false,
    'Bendera "B" (Bravo) / Lampu Merah dipasang?': false,
    'Dilarang merokok / Api terbuka di area kerja?': false,
    'Jalur pipa & kran sudah dicek benar?': false,
  };

  void _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);

    final data = {
      // Use toUtc() to match Go's RFC3339 requirement
      "date": DateTime.now().toUtc().toIso8601String(),
      "location": _location,
      "bunker_type": _bunkerType,
      "quantity_requested": _qtyRequested,
      "quantity_received": _qtyReceived,
      "checklist_data": _checklist, // Kirim JSON Checklist
      "status": "COMPLETED",
    };

    final service = Provider.of<OperationalService>(context, listen: false);
    final success = await service.createBunkerReport(data);

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Laporan Bunker Tersimpan!")),
      );
      context.pop();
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
        title: const Text("Bunker Checklist (CNM-043)"),
        backgroundColor: Colors.brown, // Warna oli/solar
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- HEADER INFO ---
              const Text(
                "Data Pengisian",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Lokasi / Pelabuhan",
                  border: OutlineInputBorder(),
                ),
                onSaved: (v) => _location = v!,
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _bunkerType,
                decoration: const InputDecoration(
                  labelText: "Jenis BBM",
                  border: OutlineInputBorder(),
                ),
                // Make sure these items include the initial value 'HSD (Solar)'
                items: ['HSD (Solar)', 'MFO', 'MDO', 'Lube Oil']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => _bunkerType = v!),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      decoration: const InputDecoration(
                        labelText: "Jml Permintaan (Ton)",
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      onSaved: (v) =>
                          _qtyRequested = double.tryParse(v ?? '0') ?? 0,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      decoration: const InputDecoration(
                        labelText: "Jml Diterima (Ton)",
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      onSaved: (v) =>
                          _qtyReceived = double.tryParse(v ?? '0') ?? 0,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),
              const Divider(thickness: 2),
              const SizedBox(height: 8),

              // --- CHECKLIST SECTION ---
              const Text(
                "Prosedur Keselamatan",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Text(
                "Pastikan semua item di bawah ini terpenuhi sebelum mulai memompa.",
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 10),

              Card(
                elevation: 2,
                child: Column(
                  children: _checklist.keys.map((key) {
                    return SwitchListTile(
                      title: Text(key, style: const TextStyle(fontSize: 14)),
                      value: _checklist[key]!,
                      activeColor: Colors.brown,
                      onChanged: (val) {
                        setState(() => _checklist[key] = val);
                      },
                    );
                  }).toList(),
                ),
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
                      : const Text("SUBMIT LAPORAN BUNKER"),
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
