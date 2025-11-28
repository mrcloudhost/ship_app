import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/crew_service.dart';

class AppraisalFormScreen extends StatefulWidget {
  final int crewId;
  final String crewName;

  const AppraisalFormScreen({
    super.key,
    required this.crewId,
    required this.crewName,
  });

  @override
  State<AppraisalFormScreen> createState() => _AppraisalFormScreenState();
}

class _AppraisalFormScreenState extends State<AppraisalFormScreen> {
  bool _isLoading = false;

  // Kriteria Penilaian (CNM-036)
  final Map<String, int> _scores = {
    'Loyalitas & Dedikasi': 3,
    'Inisiatif': 3,
    'Kedisiplinan': 3,
    'Kerja Sama Team': 3,
    'Kejujuran': 3,
    'Kemampuan Teknis': 3,
    'Kerapian & Etika': 3,
  };

  String _recommendation = 'Dipertahankan';
  String _comments = '';

  void _handleSubmit() async {
    setState(() => _isLoading = true);

    final data = {
      "crew_id": widget.crewId,
      "vessel_name": "KM. PUTRA WAJO", // Bisa dibuat dinamis
      "date": DateTime.now().toUtc().toIso8601String(),
      "score_data": _scores, // JSON Skor
      "recommendation": _recommendation,
      "comments": _comments,
    };

    final service = Provider.of<CrewService>(context, listen: false);
    final success = await service.submitAppraisal(data);

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Penilaian Tersimpan!")));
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
        title: const Text("Penilaian Kinerja (CNM-036)"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              "Menilai: ${widget.crewName}",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // List Slider Penilaian
            ..._scores.keys.map((criteria) {
              return Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        criteria,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        _getLabel(_scores[criteria]!),
                        style: TextStyle(
                          color: _getColor(_scores[criteria]!),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _scores[criteria]!.toDouble(),
                    min: 1,
                    max: 4,
                    divisions: 3,
                    activeColor: _getColor(_scores[criteria]!),
                    label: _getLabel(_scores[criteria]!),
                    onChanged: (val) {
                      setState(() => _scores[criteria] = val.toInt());
                    },
                  ),
                  const Divider(),
                ],
              );
            }),

            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _recommendation,
              decoration: const InputDecoration(
                labelText: "Rekomendasi",
                border: OutlineInputBorder(),
              ),
              items: [
                'Dipromosikan',
                'Dipertahankan',
                'Perlu Training',
                'Diturunkan',
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _recommendation = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: const InputDecoration(
                labelText: "Catatan Tambahan",
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
              onChanged: (v) => _comments = v,
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _handleSubmit,
                icon: const Icon(Icons.star),
                label: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("KIRIM PENILAIAN"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getLabel(int score) {
    switch (score) {
      case 1:
        return 'Kurang';
      case 2:
        return 'Cukup';
      case 3:
        return 'Baik';
      case 4:
        return 'Sangat Baik';
      default:
        return '';
    }
  }

  Color _getColor(int score) {
    if (score == 1) return Colors.red;
    if (score == 2) return Colors.orange;
    if (score == 3) return Colors.blue;
    return Colors.green;
  }
}
