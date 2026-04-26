class Alerte {
  final String id;
  final String idUser;
  final String idPredict;
  final String? idContact;
  final String? statusPredict;
  final DateTime timeOfAlert;

  Alerte({
    required this.id,
    required this.idUser,
    required this.idPredict,
    this.idContact,
    this.statusPredict,
    required this.timeOfAlert,
  });

  factory Alerte.fromJson(Map<String, dynamic> json) {
    final predicResult = json['predic_results'] as Map<String, dynamic>?;
    return Alerte(
      id: json['id_alerte']?.toString() ?? '0',
      idUser: json['id_user']?.toString() ?? '0',
      idPredict: json['id_predict']?.toString() ?? '0',
      idContact: json['id_contact']?.toString(),
      statusPredict: predicResult?['status_predict']?.toString(),
      timeOfAlert: json['time_of_alert'] != null
          ? DateTime.parse(json['time_of_alert'])
          : DateTime.now(),
    );
  }
}
