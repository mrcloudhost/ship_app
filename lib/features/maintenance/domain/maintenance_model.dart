class MaintenanceModel {
  final int id;
  final String date;
  final String location;
  final String description;
  final String status;
  final String result;

  MaintenanceModel({
    required this.id,
    required this.date,
    required this.location,
    required this.description,
    required this.status,
    required this.result,
  });

  // Factory: Mengubah JSON dari Backend menjadi Object Dart
  factory MaintenanceModel.fromJson(Map<String, dynamic> json) {
    return MaintenanceModel(
      id: json['id'],
      // Ambil 10 karakter pertama saja (YYYY-MM-DD) dari tanggal panjang
      date: (json['date'] as String).substring(0, 10),
      location: json['location'] ?? '-',
      description: json['description'] ?? '-',
      status: json['status'] ?? 'DRAFT',
      result: json['result'] ?? '-',
    );
  }
}
