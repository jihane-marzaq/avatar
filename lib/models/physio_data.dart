class PhysioData {
  final String id;
  final String id_user;
  final double spo2;
  final double heartRate;
  final double respiratoryRate;
  final DateTime createdAt;

  PhysioData({
    required this.id,
    required this.id_user,
    required this.spo2,
    required this.heartRate,
    required this.respiratoryRate,
    required this.createdAt,
  });

  factory PhysioData.fromJson(Map<String, dynamic> json) {
    return PhysioData(
      id: json['id_physio'].toString(),
      id_user: json['id_user'].toString(),
      spo2: (json['spo2_value'] as num).toDouble(),
      heartRate: (json['hr_value'] as num).toDouble(),
      respiratoryRate: (json['rr_value'] as num).toDouble(),
      createdAt: DateTime.parse(json['time_of_record']),
    );
  }
}
