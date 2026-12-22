/// Séance renvoyée par GET /seances. Les dates sont converties en heure locale.
class Seance {
  final int id;
  final String coursCode;
  final String coursIntitule;
  final DateTime debut;
  final DateTime fin;
  final DateTime? ouverteA;
  final DateTime? fermeeA;

  const Seance({
    required this.id,
    required this.coursCode,
    required this.coursIntitule,
    required this.debut,
    required this.fin,
    this.ouverteA,
    this.fermeeA,
  });

  factory Seance.fromJson(Map<String, dynamic> json) {
    final cours = json['cours'];

    return Seance(
      id: json['id'] as int,
      coursCode: cours is Map ? (cours['code'] ?? '') as String : '',
      coursIntitule: cours is Map ? (cours['intitule'] ?? '') as String : '',
      debut: DateTime.parse(json['debut'] as String).toLocal(),
      fin: DateTime.parse(json['fin'] as String).toLocal(),
      ouverteA: _date(json['ouverte_a']),
      fermeeA: _date(json['fermee_a']),
    );
  }

  /// Ouverte par l'enseignant et pas encore fermée : l'étudiant peut pointer.
  bool get estOuverte => ouverteA != null && fermeeA == null;

  bool get estTerminee => fermeeA != null;

  String get titre =>
      coursCode.isEmpty ? coursIntitule : '$coursCode – $coursIntitule';

  static DateTime? _date(dynamic valeur) =>
      valeur == null ? null : DateTime.parse(valeur as String).toLocal();
}
