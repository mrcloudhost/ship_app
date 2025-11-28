import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/safety_service.dart';

class EnclosedSpaceScreen extends StatefulWidget {
  const EnclosedSpaceScreen({super.key});

  @override
  State<EnclosedSpaceScreen> createState() => _EnclosedSpaceScreenState();
}

class _EnclosedSpaceScreenState extends State<EnclosedSpaceScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Input Data
  String _spaceName = '';
  String _reason = '';
  String _personnel = ''; // Daftar nama orang yg masuk

  // Gas Readings
  String _oxygenLevel = '20.9%';
  String _lelLevel = '0%';
  String _toxicGas = '0 ppm';

  // Checklist
  bool _ventilation = false;
  bool _lighting = false;
  bool _breathingApparatus = false;
  bool _communication = false;
  bool _rescueStandby = false;

  void _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);

    // Format data sesuai Backend (EnclosedSpaceEntry struct)
    final data = {
      "space_name": _spaceName,
      "reason": _reason,
      "personnel_log": _personnel,

      // Hasil Ukur Udara
      "oxygen_level": _oxygenLevel,
      "lel_level": _lelLevel,
      "toxic_gas": _toxicGas,
      "checked_at": DateTime.now().toUtc().toIso8601String(),

      // Checklist Boolean
      "ventilation": _ventilation,
      "lighting": _lighting,
      "breathing_apparatus": _breathingApparatus,
      "communication": _communication,
      "rescue_standby": _rescueStandby,
    };

    final service = Provider.of<SafetyService>(context, listen: false);
    final success = await service.createEnclosedSpace(data);

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ijin Masuk Ruang Tertutup Tercatat!")),
      );
      context.pop(); // Kembali ke Menu Safety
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
        title: const Text("Enclosed Space (CNM-047)"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle("1. Informasi Ruangan"),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Nama Ruang / Tangki",
                  hintText: "Contoh: Tangki Ballast No. 1 Kanan",
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
                onSaved: (val) => _spaceName = val!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Alasan Masuk",
                  hintText: "Contoh: Inspeksi kebocoran / Pembersihan",
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
                onSaved: (val) => _reason = val!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Nama Personil Masuk",
                  hintText: "Budi, Anto, Joko",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.people),
                ),
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
                onSaved: (val) => _personnel = val!,
              ),

              const SizedBox(height: 20),
              _buildSectionTitle("2. Hasil Pengukuran Gas"),
              Card(
                color: Colors.indigo[50],
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: "20.9%",
                          decoration: const InputDecoration(
                            labelText: "Oksigen (O2)",
                          ),
                          onSaved: (val) => _oxygenLevel = val!,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          initialValue: "0%",
                          decoration: const InputDecoration(
                            labelText: "Explosive (LEL)",
                          ),
                          onSaved: (val) => _lelLevel = val!,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          initialValue: "0 ppm",
                          decoration: const InputDecoration(
                            labelText: "Toxic (H2S/CO)",
                          ),
                          onSaved: (val) => _toxicGas = val!,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
              _buildSectionTitle("3. Checklist Keselamatan"),
              Card(
                elevation: 2,
                child: Column(
                  children: [
                    _buildSwitch(
                      "Ventilasi cukup?",
                      _ventilation,
                      (val) => _ventilation = val,
                    ),
                    const Divider(height: 1),
                    _buildSwitch(
                      "Penerangan cukup?",
                      _lighting,
                      (val) => _lighting = val,
                    ),
                    const Divider(height: 1),
                    _buildSwitch(
                      "Alat Bantu Pernapasan (SCBA) ready?",
                      _breathingApparatus,
                      (val) => _breathingApparatus = val,
                    ),
                    const Divider(height: 1),
                    _buildSwitch(
                      "Komunikasi lancar?",
                      _communication,
                      (val) => _communication = val,
                    ),
                    const Divider(height: 1),
                    _buildSwitch(
                      "Tim Penyelamat Standby?",
                      _rescueStandby,
                      (val) => _rescueStandby = val,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _handleSubmit,
                  icon: const Icon(Icons.login),
                  label: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("SIMPAN IJIN MASUK"),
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

  Widget _buildSwitch(String title, bool value, Function(bool) onChanged) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(fontSize: 14)),
      value: value,
      activeColor: Colors.indigo,
      onChanged: (val) => setState(() => onChanged(val)),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.indigo,
        ),
      ),
    );
  }
}
