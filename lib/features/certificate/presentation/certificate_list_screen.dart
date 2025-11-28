import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../data/certificate_service.dart';

class CertificateListScreen extends StatefulWidget {
  const CertificateListScreen({super.key});

  @override
  State<CertificateListScreen> createState() => _CertificateListScreenState();
}

class _CertificateListScreenState extends State<CertificateListScreen> {
  late Future<List<Map<String, dynamic>>> _certFuture;

  @override
  void initState() {
    super.initState();
    _refreshList();
  }

  void _refreshList() {
    setState(() {
      final service = Provider.of<CertificateService>(context, listen: false);
      _certFuture = service.getCertificates();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Monitoring Sertifikat (CNM-037)"),
        backgroundColor: Colors.cyan[800],
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await context.push('/certificate/new');
          _refreshList();
        },
        backgroundColor: Colors.cyan[800],
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _certFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snapshot.data ?? [];

          if (list.isEmpty) {
            return const Center(child: Text("Belum ada sertifikat terdaftar."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final cert = list[index];
              return _buildCertCard(cert);
            },
          );
        },
      ),
    );
  }

  Widget _buildCertCard(Map<String, dynamic> cert) {
    final expiryDate = DateTime.parse(cert['expiry_date']);
    final daysLeft = expiryDate.difference(DateTime.now()).inDays;

    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (daysLeft < 0) {
      statusColor = Colors.red;
      statusText = "EXPIRED (${daysLeft.abs()} hari lalu)";
      statusIcon = Icons.error;
    } else if (daysLeft < 60) {
      statusColor = Colors.orange;
      statusText = "WARNING ($daysLeft hari lagi)";
      statusIcon = Icons.warning;
    } else {
      statusColor = Colors.green;
      statusText = "ACTIVE ($daysLeft hari lagi)";
      statusIcon = Icons.check_circle;
    }

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: statusColor, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(Icons.verified_user, size: 40, color: statusColor),
        title: Text(
          cert['name'],
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text("No: ${cert['number']}"),
            Text("Penerbit: ${cert['issued_by']}"),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(statusIcon, size: 16, color: statusColor),
                const SizedBox(width: 4),
                Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Text(
              "Exp: ${DateFormat('dd MMM yyyy').format(expiryDate)}",
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
