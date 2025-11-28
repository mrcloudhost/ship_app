import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/compliance_service.dart';
import '../data/compliance_data.dart';

class DailyChecklistScreen extends StatefulWidget {
  const DailyChecklistScreen({super.key});

  @override
  State<DailyChecklistScreen> createState() => _DailyChecklistScreenState();
}

class _DailyChecklistScreenState extends State<DailyChecklistScreen> {
  bool _isLoading = false;
  // Copy template ke state agar bisa dicentang
  final Map<String, bool> _answers = Map.from(
    ComplianceData.dailyChecklistTemplate,
  );

  void _handleSubmit() async {
    setState(() => _isLoading = true);

    final data = {
      "date": DateTime.now().toUtc().toIso8601String(),
      "checklist_type": "DAILY_DECK",
      "checklist_data": _answers, // Kirim sebagai JSON
    };

    final service = Provider.of<ComplianceService>(context, listen: false);
    final success = await service.submitOpsChecklist(data);

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Checklist Harian Disimpan!")),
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
        title: const Text("Harian Dek (CNM-056)"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: _answers.keys.map((question) {
                return CheckboxListTile(
                  title: Text(question),
                  value: _answers[question],
                  onChanged: (val) => setState(() => _answers[question] = val!),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _handleSubmit,
                icon: const Icon(Icons.check),
                label: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("SIMPAN CHECKLIST"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
