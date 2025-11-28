import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/inspection_data.dart';
import '../data/inspection_service.dart';

class InspectionFormScreen extends StatefulWidget {
  const InspectionFormScreen({super.key});

  @override
  State<InspectionFormScreen> createState() => _InspectionFormScreenState();
}

class _InspectionFormScreenState extends State<InspectionFormScreen> {
  String _department = 'DECK'; // Default
  int _quarter = 1;
  int _year = DateTime.now().year;

  bool _isLoading = false;

  // Variabel untuk menyimpan jawaban User
  // Struktur: { "1. KONDISI UMUM": { "Lambung...": "Ya", ... } }
  final Map<String, Map<String, dynamic>> _answers = {};

  // Load Template saat departemen berubah
  Map<String, dynamic> get _currentTemplate => _department == 'DECK'
      ? InspectionData.deckTemplate
      : InspectionData.engineTemplate;

  @override
  void initState() {
    super.initState();
    _initAnswers();
  }

  // Inisialisasi map jawaban kosong berdasarkan template
  void _initAnswers() {
    _answers.clear();
    final sections = _currentTemplate['sections'] as List;
    for (var section in sections) {
      String title = section['title'];
      _answers[title] = {};

      for (var item in section['items']) {
        // Default value: false untuk checkbox, '' untuk text
        if (item['type'] == 'checkbox') {
          _answers[title]![item['question']] = false;
        } else {
          _answers[title]![item['question']] = '';
        }
      }
    }
  }

  void _handleSubmit() async {
    setState(() => _isLoading = true);

    // Siapkan Payload untuk Backend
    final payload = {
      "department": _department,
      "quarter": _quarter,
      "year": _year,
      "location": "Di Laut / Pelabuhan", // Bisa dibuat inputan jika mau
      "date": DateTime.now().toUtc().toIso8601String(),

      // Kirim seluruh Map jawaban sebagai JSON Blob
      "checklist_data": _answers,
    };

    final service = Provider.of<InspectionService>(context, listen: false);
    final success = await service.submitInspection(payload);

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Laporan Inspeksi Tersimpan!")),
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
    // Ambil list section dari template
    final sections = _currentTemplate['sections'] as List;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Inspeksi Triwulan"),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // --- Header Filter (Dept & Quarter) ---
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.purple[50],
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _department,
                    decoration: const InputDecoration(labelText: "Departemen"),
                    items: ['DECK', 'ENGINE']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) {
                      setState(() {
                        _department = val!;
                        _initAnswers(); // Reset jawaban jika ganti dept
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _quarter,
                    decoration: const InputDecoration(
                      labelText: "Triwulan (Q)",
                    ),
                    items: [1, 2, 3, 4]
                        .map(
                          (e) => DropdownMenuItem(value: e, child: Text("Q$e")),
                        )
                        .toList(),
                    onChanged: (val) => setState(() => _quarter = val!),
                  ),
                ),
              ],
            ),
          ),

          // --- Dynamic List Form ---
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sections.length,
              itemBuilder: (context, index) {
                return _buildSectionCard(sections[index]);
              },
            ),
          ),

          // --- Tombol Submit ---
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(blurRadius: 5, color: Colors.black12)],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _handleSubmit,
                icon: const Icon(Icons.save),
                label: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("SIMPAN HASIL INSPEKSI"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget untuk Satu Bab (Section)
  Widget _buildSectionCard(Map<String, dynamic> sectionData) {
    String title = sectionData['title'];
    List items = sectionData['items'];

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: ExpansionTile(
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.purple,
          ),
        ),
        initiallyExpanded: true, // Default terbuka agar mudah diisi
        children: items.map<Widget>((item) {
          String question = item['question'];
          String type = item['type'];

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: type == 'checkbox'
                ? _buildCheckboxItem(title, question)
                : _buildTextItem(title, question),
          );
        }).toList(),
      ),
    );
  }

  // Widget Pertanyaan Checkbox (Ya/Tidak)
  Widget _buildCheckboxItem(String sectionTitle, String question) {
    // Ambil nilai saat ini dari map _answers
    bool currentValue = _answers[sectionTitle]?[question] ?? false;

    return CheckboxListTile(
      title: Text(question, style: const TextStyle(fontSize: 14)),
      value: currentValue,
      activeColor: Colors.purple,
      dense: true,
      onChanged: (val) {
        setState(() {
          _answers[sectionTitle]![question] = val;
        });
      },
    );
  }

  // Widget Pertanyaan Teks (Keterangan)
  Widget _buildTextItem(String sectionTitle, String question) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 4),
          child: Text(
            question,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ),
        TextFormField(
          initialValue: _answers[sectionTitle]?[question] ?? '',
          decoration: const InputDecoration(
            hintText: "Isi keterangan...",
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          ),
          onChanged: (val) {
            _answers[sectionTitle]![question] = val;
          },
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
