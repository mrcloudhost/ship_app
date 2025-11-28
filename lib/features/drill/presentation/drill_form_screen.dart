import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/drill_data.dart';
import '../data/drill_service.dart';

class DrillFormScreen extends StatefulWidget {
  const DrillFormScreen({super.key});

  @override
  State<DrillFormScreen> createState() => _DrillFormScreenState();
}

class _DrillFormScreenState extends State<DrillFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Data Form
  String _drillType = 'FIRE'; // Default
  String _location = '';
  String _scenario = '';
  int _duration = 30;
  int _participants = 0;
  String _absentCrew = '-';
  String _comments = '-';

  // Checklist State (Pertanyaan: Jawaban)
  Map<String, bool> _checklistAnswers = {};

  @override
  void initState() {
    super.initState();
    _loadChecklist();
  }

  // Load pertanyaan berdasarkan tipe latihan
  void _loadChecklist() {
    setState(() {
      _checklistAnswers.clear();
      final questions = DrillData.checklists[_drillType] ?? [];
      for (var q in questions) {
        _checklistAnswers[q] = false;
      }
    });
  }

  void _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);

    final data = {
      "drill_type": _drillType,
      "date": DateTime.now().toUtc().toIso8601String(),
      "location": _location,
      "duration": _duration,
      "scenario": _scenario,
      "total_participants": _participants,
      "absent_crew": _absentCrew,
      "master_comments": _comments,
      // Kirim Map Checklist sebagai JSON
      "checklist_data": _checklistAnswers,
    };

    final service = Provider.of<DrillService>(context, listen: false);
    final success = await service.submitDrillReport(data);

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Laporan Latihan Tersimpan!")),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Gagal menyimpan data.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Input Latihan (Drill)"),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Pilih Jenis Latihan
              DropdownButtonFormField<String>(
                value: _drillType,
                decoration: const InputDecoration(
                  labelText: "Jenis Latihan",
                  border: OutlineInputBorder(),
                ),
                items: DrillData.checklists.keys.map((key) {
                  return DropdownMenuItem(
                    value: key,
                    child: Text(DrillData.getLabel(key)),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    _drillType = val!;
                    _loadChecklist(); // Refresh checklist
                  });
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Lokasi Latihan (ex: Selat Sunda)",
                  border: OutlineInputBorder(),
                ),
                onSaved: (v) => _location = v!,
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Skenario (ex: Kebakaran di Dapur)",
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
                onSaved: (v) => _scenario = v!,
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: "30",
                      decoration: const InputDecoration(
                        labelText: "Durasi (Menit)",
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      onSaved: (v) => _duration = int.tryParse(v ?? '0') ?? 0,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      initialValue: "15",
                      decoration: const InputDecoration(
                        labelText: "Jml Peserta",
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      onSaved: (v) =>
                          _participants = int.tryParse(v ?? '0') ?? 0,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Kru Absen (Nama & Alasan)",
                  border: OutlineInputBorder(),
                ),
                onSaved: (v) => _absentCrew = v!.isEmpty ? '-' : v,
              ),

              const SizedBox(height: 24),
              const Text(
                "Checklist Pelaksanaan:",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),

              // Checklist Dinamis
              Card(
                child: Column(
                  children: _checklistAnswers.keys.map((question) {
                    return CheckboxListTile(
                      title: Text(question),
                      value: _checklistAnswers[question],
                      activeColor: Colors.deepOrange,
                      onChanged: (val) {
                        setState(() {
                          _checklistAnswers[question] = val ?? false;
                        });
                      },
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Komentar Nakhoda / Evaluasi",
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
                onSaved: (v) => _comments = v!.isEmpty ? '-' : v,
              ),

              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _handleSubmit,
                  icon: const Icon(Icons.send),
                  label: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("KIRIM LAPORAN"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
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
