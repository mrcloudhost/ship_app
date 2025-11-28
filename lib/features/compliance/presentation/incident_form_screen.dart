import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/compliance_service.dart';
import '../../../shared/image_input_widget.dart'; // <--- Import Widget Foto

class IncidentFormScreen extends StatefulWidget {
  const IncidentFormScreen({super.key});

  @override
  State<IncidentFormScreen> createState() => _IncidentFormScreenState();
}

class _IncidentFormScreenState extends State<IncidentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  String _incidentType = 'COLLISION';
  String _location = '';
  String _description = '';
  String _victims = '-';
  String _damageDesc = '-';
  String _pollutionEst = '-';
  String _weather = '';
  String _photoUrl = ''; // <--- Variabel Foto

  void _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);

    final data = {
      "date": DateTime.now().toUtc().toIso8601String(),
      "incident_type": _incidentType,
      "location": _location,
      "description": _description,
      "victims": _victims,
      "damage_desc": _damageDesc,
      "pollution_est": _pollutionEst,
      "weather_condition": _weather,
      "photo_url": _photoUrl, // <--- Kirim URL Foto
      "status": "OPEN",
    };

    final service = Provider.of<ComplianceService>(context, listen: false);
    final success = await service.reportIncident(data);

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Laporan Insiden Terkirim!")),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Gagal mengirim laporan.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Lapor Insiden (CNM-002)"),
        backgroundColor: Colors.red[900],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                value: _incidentType,
                decoration: const InputDecoration(
                  labelText: "Jenis Insiden",
                  border: OutlineInputBorder(),
                ),
                items:
                    [
                          {'val': 'COLLISION', 'label': 'Tubrukan'},
                          {'val': 'GROUNDING', 'label': 'Kandas'},
                          {'val': 'FIRE', 'label': 'Kebakaran'},
                          {'val': 'POLLUTION', 'label': 'Pencemaran'},
                          {
                            'val': 'MAN_OVERBOARD',
                            'label': 'Orang Jatuh ke Laut',
                          },
                          {'val': 'OTHER', 'label': 'Lainnya'},
                        ]
                        .map(
                          (e) => DropdownMenuItem(
                            value: e['val'],
                            child: Text(e['label']!),
                          ),
                        )
                        .toList(),
                onChanged: (v) => setState(() => _incidentType = v!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Lokasi Kejadian",
                  border: OutlineInputBorder(),
                ),
                onSaved: (v) => _location = v!,
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Kronologi Singkat",
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                onSaved: (v) => _description = v!,
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              // --- Detail Dampak ---
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Korban Jiwa/Luka",
                  border: OutlineInputBorder(),
                ),
                onSaved: (v) => _victims = v!,
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Kerusakan Kapal",
                  border: OutlineInputBorder(),
                ),
                onSaved: (v) => _damageDesc = v!,
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Estimasi Pencemaran",
                  border: OutlineInputBorder(),
                ),
                onSaved: (v) => _pollutionEst = v!,
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Kondisi Cuaca",
                  border: OutlineInputBorder(),
                ),
                onSaved: (v) => _weather = v!,
              ),

              const SizedBox(height: 24),

              // --- WIDGET FOTO ---
              const Text(
                "Bukti Foto Kejadian:",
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
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _handleSubmit,
                  icon: const Icon(Icons.warning),
                  label: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("KIRIM LAPORAN BAHAYA"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[900],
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
