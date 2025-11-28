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
      "vessel_name": "KM. PUTRA WAJO",
      "date": DateTime.now().toUtc().toIso8601String(),
      "score_data": _scores,
      "recommendation": _recommendation,
      "comments": _comments,
    };

    final service = Provider.of<CrewService>(context, listen: false);
    final success = await service.submitAppraisal(data);

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Penilaian Tersimpan!"),
          backgroundColor: Colors.black,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Gagal menyimpan."),
          backgroundColor: Colors.grey[900],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  double get _averageScore {
    final total = _scores.values.reduce((a, b) => a + b);
    return total / _scores.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          "Penilaian Kinerja",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
            letterSpacing: -0.5,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.person_outline,
                          color: Colors.black,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Menilai Kru",
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.crewName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star, color: Colors.black, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          "Rata-rata: ${_averageScore.toStringAsFixed(1)}",
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              "Kriteria Penilaian",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Geser slider untuk memberikan nilai",
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),

            // List Slider Penilaian
            ..._scores.keys.map((criteria) {
              final score = _scores[criteria]!;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            criteria,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _getColor(score),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _getLabel(score),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SliderTheme(
                      data: SliderThemeData(
                        activeTrackColor: Colors.black,
                        inactiveTrackColor: Colors.grey[200],
                        thumbColor: Colors.black,
                        overlayColor: Colors.black.withOpacity(0.1),
                        trackHeight: 4,
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 8,
                        ),
                      ),
                      child: Slider(
                        value: score.toDouble(),
                        min: 1,
                        max: 4,
                        divisions: 3,
                        onChanged: (val) {
                          setState(() => _scores[criteria] = val.toInt());
                        },
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "1 - Kurang",
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                        ),
                        Text(
                          "4 - Sangat Baik",
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 24),

            DropdownButtonFormField<String>(
              value: _recommendation,
              style: const TextStyle(fontSize: 15, color: Colors.black),
              decoration: InputDecoration(
                labelText: "Rekomendasi",
                labelStyle: const TextStyle(color: Colors.grey),
                prefixIcon: const Icon(
                  Icons.recommend_outlined,
                  color: Colors.black,
                ),
                filled: true,
                fillColor: Colors.grey[50],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.black, width: 2),
                ),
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
              style: const TextStyle(fontSize: 15),
              decoration: InputDecoration(
                labelText: "Catatan Tambahan",
                labelStyle: const TextStyle(color: Colors.grey),
                hintText: "Tulis catatan penilaian...",
                hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
                prefixIcon: const Icon(
                  Icons.note_outlined,
                  color: Colors.black,
                ),
                filled: true,
                fillColor: Colors.grey[50],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.black, width: 2),
                ),
              ),
              maxLines: 3,
              onChanged: (v) => _comments = v,
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey[400],
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.star_outline, size: 22),
                          SizedBox(width: 8),
                          Text(
                            "KIRIM PENILAIAN",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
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
    // Gunakan grayscale untuk konsistensi
    switch (score) {
      case 1:
        return Colors.grey[800]!; // Paling gelap untuk kurang
      case 2:
        return Colors.grey[600]!; // Medium untuk cukup
      case 3:
        return Colors.grey[500]!; // Light untuk baik
      case 4:
        return Colors.black; // Hitam untuk sangat baik
      default:
        return Colors.grey;
    }
  }
}
