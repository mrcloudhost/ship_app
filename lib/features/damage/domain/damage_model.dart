class DamageModel {
  final int id;
  final String date;
  final String componentName;
  final String damageDetail;
  final String status; // OPEN, REPAIRED, CLOSED
  final String department;

  DamageModel({
    required this.id,
    required this.date,
    required this.componentName,
    required this.damageDetail,
    required this.status,
    required this.department,
  });

  factory DamageModel.fromJson(Map<String, dynamic> json) {
    return DamageModel(
      id: json['id'],
      date: (json['date'] as String).substring(0, 10),
      componentName: json['component_name'] ?? '-',
      damageDetail: json['damage_detail'] ?? '-',
      status: json['status'] ?? 'OPEN',
      department: json['department'] ?? 'DECK',
    );
  }
}
