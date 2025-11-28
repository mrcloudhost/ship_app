import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/supply_service.dart';

class SupplyFormScreen extends StatefulWidget {
  const SupplyFormScreen({super.key});

  @override
  State<SupplyFormScreen> createState() => _SupplyFormScreenState();
}

class _SupplyFormScreenState extends State<SupplyFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Data Form
  String _selectedDept = 'DECK'; // Default

  // List Barang (Dinamis)
  // Setiap item adalah Map {name, stock, qty, unit}
  final List<Map<String, dynamic>> _items = [];

  bool _isLoading = false;

  // Saat pertama kali buka, otomatis tambah 1 baris kosong
  @override
  void initState() {
    super.initState();
    _addItemRow();
  }

  void _addItemRow() {
    setState(() {
      _items.add({
        'item_name': '',
        'remaining_stock': 0,
        'requested_quantity': 0,
        'unit': 'Pcs', // Default unit
      });
    });
  }

  void _removeItemRow(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  void _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    // Validasi minimal 1 barang
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Minimal harus ada 1 barang!")),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Panggil Service
    final service = Provider.of<SupplyService>(context, listen: false);
    final success = await service.createSupplyRequest(
      department: _selectedDept,
      items: _items,
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Permintaan Barang Terkirim!")),
      );
      context.pop(); // Kembali ke Dashboard
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal mengirim permintaan.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Form Permintaan (CNM-080)"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // --- Header Bagian (Departemen) ---
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.green[50],
              child: Row(
                children: [
                  const Text(
                    "Departemen:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedDept,
                      items: ['DECK', 'ENGINE'].map((dept) {
                        return DropdownMenuItem(value: dept, child: Text(dept));
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedDept = val!),
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 0,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // --- List Barang Input ---
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _items.length,
                separatorBuilder: (ctx, i) =>
                    const Divider(height: 30, thickness: 2),
                itemBuilder: (context, index) {
                  return _buildItemRow(index);
                },
              ),
            ),

            // --- Tombol Aksi Bawah ---
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  OutlinedButton.icon(
                    onPressed: _addItemRow,
                    icon: const Icon(Icons.add),
                    label: const Text("Tambah Barang Lain"),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 45),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "KIRIM PERMINTAAN",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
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

  // Widget Baris Input Barang
  Widget _buildItemRow(int index) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Barang #${index + 1}",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            if (_items.length > 1)
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _removeItemRow(index),
                tooltip: "Hapus Baris",
              ),
          ],
        ),

        // Nama Barang
        TextFormField(
          initialValue: _items[index]['item_name'],
          decoration: const InputDecoration(
            labelText: "Nama Barang (ex: Cat Tembok)",
          ),
          validator: (val) => val == null || val.isEmpty ? 'Wajib diisi' : null,
          onChanged: (val) => _items[index]['item_name'] = val,
        ),

        const SizedBox(height: 8),

        Row(
          children: [
            // Sisa Stok
            Expanded(
              child: TextFormField(
                initialValue: _items[index]['remaining_stock'].toString(),
                decoration: const InputDecoration(labelText: "Sisa di Kapal"),
                keyboardType: TextInputType.number,
                onChanged: (val) =>
                    _items[index]['remaining_stock'] = int.tryParse(val) ?? 0,
              ),
            ),
            const SizedBox(width: 12),
            // Jumlah Diminta
            Expanded(
              child: TextFormField(
                initialValue: _items[index]['requested_quantity'].toString(),
                decoration: const InputDecoration(labelText: "Jml Diminta"),
                keyboardType: TextInputType.number,
                validator: (val) =>
                    (int.tryParse(val ?? '0') ?? 0) <= 0 ? 'Min 1' : null,
                onChanged: (val) => _items[index]['requested_quantity'] =
                    int.tryParse(val) ?? 0,
              ),
            ),
            const SizedBox(width: 12),
            // Satuan
            SizedBox(
              width: 80,
              child: TextFormField(
                initialValue: _items[index]['unit'],
                decoration: const InputDecoration(labelText: "Satuan"),
                onChanged: (val) => _items[index]['unit'] = val,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
