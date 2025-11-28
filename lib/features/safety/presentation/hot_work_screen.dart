import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../data/safety_service.dart';

class HotWorkScreen extends StatefulWidget {
  const HotWorkScreen({super.key});

  @override
  State<HotWorkScreen> createState() => _HotWorkScreenState();
}

class _HotWorkScreenState extends State<HotWorkScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Input Teks
  String _location = '';
  String _workDesc = '';
  String _personnel = '';
  String _lelLevel = '0%';
  String _gasTester = '';

  // Input Waktu (Valid From - To)
  DateTime? _validFrom;
  DateTime? _validTo;
  final _fromController = TextEditingController();
  final _toController = TextEditingController();

  // Input Checklist (Boolean)
  bool _gasCheckDone = false;
  bool _equipmentClean = false;
  bool _fireWatchStandby = false;
  bool _ventilationGood = false;

  // Helper pilih tanggal & jam
  Future<void> _selectDateTime(BuildContext context, bool isFrom) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null) return;

    final dateTime = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    setState(() {
      if (isFrom) {
        _validFrom = dateTime;
        _fromController.text = DateFormat('yyyy-MM-dd HH:mm').format(dateTime);
      } else {
        _validTo = dateTime;
        _toController.text = DateFormat('yyyy-MM-dd HH:mm').format(dateTime);
      }
    });
  }

  void _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    if (_validFrom == null || _validTo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Tentukan masa berlaku ijin kerja!")),
      );
      return;
    }

    setState(() => _isLoading = true);

    final data = {
      "location": _location,
      "work_description": _workDesc,
      "personnel_names": _personnel,
      // Kirim format UTC standar
      "valid_from": _validFrom!.toUtc().toIso8601String(),
      "valid_to": _validTo!.toUtc().toIso8601String(),

      // Checklist Boolean
      "gas_check_done": _gasCheckDone,
      "equipment_clean": _equipmentClean,
      "fire_watch_standby": _fireWatchStandby,
      "ventilation_good": _ventilationGood,

      // Data Tambahan
      "lel_level": _lelLevel,
      "gas_tester": _gasTester,
    };

    final service = Provider.of<SafetyService>(context, listen: false);
    final success = await service.createHotWork(data);

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ijin Kerja Panas Berhasil Diajukan!")),
      );
      context.pop();
    } else if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Gagal mengirim data.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Hot Work Permit (CNM-042)"),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle("1. Detail Pekerjaan"),
              TextFormField(
                decoration: const InputDecoration(labelText: "Lokasi Kerja"),
                onSaved: (val) => _location = val!,
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
              ),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Uraian Pekerjaan (Las/Gerinda)",
                ),
                maxLines: 2,
                onSaved: (val) => _workDesc = val!,
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
              ),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Nama Personil Yan Bekerja",
                ),
                onSaved: (val) => _personnel = val!,
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              _buildSectionTitle("2. Masa Berlaku Ijin"),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _fromController,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: "Dari Jam",
                        icon: Icon(Icons.access_time),
                      ),
                      onTap: () => _selectDateTime(context, true),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _toController,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: "Sampai Jam",
                        icon: Icon(Icons.access_time_filled),
                      ),
                      onTap: () => _selectDateTime(context, false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              _buildSectionTitle("3. Checklist Keselamatan"),
              Card(
                elevation: 2,
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text("Gas Test Dilakukan?"),
                      subtitle: const Text("Cek gas mudah terbakar"),
                      value: _gasCheckDone,
                      activeColor: Colors.blue,
                      onChanged: (val) => setState(() => _gasCheckDone = val),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text("Peralatan Bersih?"),
                      subtitle: const Text("Bebas minyak/kotoran"),
                      value: _equipmentClean,
                      activeColor: Colors.blue,
                      onChanged: (val) => setState(() => _equipmentClean = val),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text("Fire Watch Standby?"),
                      subtitle: const Text("Ada pengawas api"),
                      value: _fireWatchStandby,
                      activeColor: Colors.blue,
                      onChanged: (val) =>
                          setState(() => _fireWatchStandby = val),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text("Ventilasi Cukup?"),
                      value: _ventilationGood,
                      activeColor: Colors.blue,
                      onChanged: (val) =>
                          setState(() => _ventilationGood = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (_gasCheckDone) ...[
                _buildSectionTitle("4. Hasil Gas Test"),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        initialValue: "0%",
                        decoration: const InputDecoration(
                          labelText: "Level LEL (%)",
                        ),
                        onSaved: (val) => _lelLevel = val!,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        decoration: const InputDecoration(
                          labelText: "Nama Pengetes Gas",
                        ),
                        onSaved: (val) => _gasTester = val ?? '-',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _handleSubmit,
                  icon: const Icon(Icons.security),
                  label: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("AJUKAN IJIN KERJA"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[800],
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

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.blueGrey,
        ),
      ),
    );
  }
}
