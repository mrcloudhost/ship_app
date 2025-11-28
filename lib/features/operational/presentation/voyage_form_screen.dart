import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../data/operational_service.dart';

class VoyageFormScreen extends StatefulWidget {
  const VoyageFormScreen({super.key});

  @override
  State<VoyageFormScreen> createState() => _VoyageFormScreenState();
}

class _VoyageFormScreenState extends State<VoyageFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Header Data
  String _voyageNumber = '';
  String _deptPort = '';
  String _arrPort = '';
  DateTime _etd = DateTime.now();
  DateTime _eta = DateTime.now().add(const Duration(days: 3));

  // Data Teknis
  double _draftFwd = 0;
  double _draftAft = 0;
  double _ukc = 0;

  // Controller Tgl
  final _etdCtrl = TextEditingController();
  final _etaCtrl = TextEditingController();

  // List Waypoints
  final List<Map<String, dynamic>> _waypoints = [];

  @override
  void initState() {
    super.initState();
    _etdCtrl.text = DateFormat('yyyy-MM-dd HH:mm').format(_etd);
    _etaCtrl.text = DateFormat('yyyy-MM-dd HH:mm').format(_eta);
    _addWaypoint(); // Tambah 1 baris awal
  }

  void _addWaypoint() {
    setState(() {
      _waypoints.add({
        "sequence": _waypoints.length + 1,
        "latitude": "",
        "longitude": "",
        "course": 0.0,
        "distance": 0.0,
        "chart_no": "",
      });
    });
  }

  void _removeWaypoint(int index) {
    setState(() {
      _waypoints.removeAt(index);
      // Re-index sequence
      for (int i = 0; i < _waypoints.length; i++) {
        _waypoints[i]['sequence'] = i + 1;
      }
    });
  }

  Future<void> _selectDateTime(bool isEtd) async {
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

    final dt = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    setState(() {
      if (isEtd) {
        _etd = dt;
        _etdCtrl.text = DateFormat('yyyy-MM-dd HH:mm').format(dt);
      } else {
        _eta = dt;
        _etaCtrl.text = DateFormat('yyyy-MM-dd HH:mm').format(dt);
      }
    });
  }

  void _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);

    // Hitung total distance otomatis
    double totalDist = 0;
    for (var wp in _waypoints) {
      totalDist += (wp['distance'] as num).toDouble();
    }

    final data = {
      "voyage_number": _voyageNumber,
      "departure_port": _deptPort,
      "arrival_port": _arrPort,
      "etd": _etd.toUtc().toIso8601String(),
      "eta": _eta.toUtc().toIso8601String(),
      "draft_fwd": _draftFwd,
      "draft_aft": _draftAft,
      "ukc": _ukc,
      "total_distance": totalDist,
      "waypoints": _waypoints,
      "status": "DRAFT",
    };

    final service = Provider.of<OperationalService>(context, listen: false);
    final success = await service.createVoyagePlan(data);

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Voyage Plan Tersimpan!")));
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
        title: const Text("Voyage Plan (CNM-024)"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // --- HEADER INFO ---
            ExpansionTile(
              title: const Text(
                "Informasi Pelayaran",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              initiallyExpanded: true,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: "Nomor Voyage",
                        ),
                        onSaved: (val) => _voyageNumber = val!,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              decoration: const InputDecoration(
                                labelText: "Pelabuhan Asal",
                              ),
                              onSaved: (v) => _deptPort = v!,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              decoration: const InputDecoration(
                                labelText: "Pelabuhan Tujuan",
                              ),
                              onSaved: (v) => _arrPort = v!,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _etdCtrl,
                              decoration: const InputDecoration(
                                labelText: "ETD",
                                icon: Icon(Icons.calendar_today),
                              ),
                              readOnly: true,
                              onTap: () => _selectDateTime(true),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _etaCtrl,
                              decoration: const InputDecoration(
                                labelText: "ETA",
                                icon: Icon(Icons.calendar_today),
                              ),
                              readOnly: true,
                              onTap: () => _selectDateTime(false),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              decoration: const InputDecoration(
                                labelText: "Draft Depan (m)",
                              ),
                              keyboardType: TextInputType.number,
                              onSaved: (v) =>
                                  _draftFwd = double.parse(v ?? '0'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              decoration: const InputDecoration(
                                labelText: "Draft Blk (m)",
                              ),
                              keyboardType: TextInputType.number,
                              onSaved: (v) =>
                                  _draftAft = double.parse(v ?? '0'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              decoration: const InputDecoration(
                                labelText: "UKC (m)",
                              ),
                              keyboardType: TextInputType.number,
                              onSaved: (v) => _ukc = double.parse(v ?? '0'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // --- WAYPOINTS LIST ---
            Container(
              padding: const EdgeInsets.all(8),
              color: Colors.teal[50],
              width: double.infinity,
              child: const Text(
                "Rute & Waypoints",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: _waypoints.length,
                itemBuilder: (context, index) => _buildWaypointRow(index),
              ),
            ),

            // --- TOMBOL AKSI ---
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  OutlinedButton.icon(
                    onPressed: _addWaypoint,
                    icon: const Icon(Icons.add_location),
                    label: const Text("Tambah Waypoint"),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("SIMPAN RENCANA PELAYARAN"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWaypointRow(int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "WP #${index + 1}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (_waypoints.length > 1)
                  InkWell(
                    child: const Icon(Icons.close, color: Colors.red, size: 20),
                    onTap: () => _removeWaypoint(index),
                  ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(
                      labelText: "Lintang (Lat)",
                      hintText: "06° 12.5' S",
                    ),
                    onChanged: (v) => _waypoints[index]['latitude'] = v,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(
                      labelText: "Bujur (Long)",
                      hintText: "106° 40.0' E",
                    ),
                    onChanged: (v) => _waypoints[index]['longitude'] = v,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(
                      labelText: "Haluan (°)",
                      suffixText: "deg",
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (v) =>
                        _waypoints[index]['course'] = double.tryParse(v) ?? 0,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(labelText: "Jarak (NM)"),
                    keyboardType: TextInputType.number,
                    onChanged: (v) =>
                        _waypoints[index]['distance'] = double.tryParse(v) ?? 0,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(labelText: "No. Peta"),
                    onChanged: (v) => _waypoints[index]['chart_no'] = v,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
