/// Présence renvoyée par GET /mes-presences. Les dates sont en heure locale.
class Presence {
  final int id;
  final int seanceId;
  final String cours;
  final DateTime debut;
  final DateTime pointeeA;

  const Presence({
    required this.id,
    required this.seanceId,
    required this.cours,
    required this.debut,
    required this.pointeeA,
  });

  factory Presence.fromJson(Map<String, dynamic> json) {
    return Presence(
      id: json['id'] as int,
      seanceId: json['seance_id'] as int,
      cours: (json['cours'] ?? '') as String,
      debut: DateTime.parse(json['debut'] as String).toLocal(),
      pointeeA: DateTime.parse(json['pointee_a'] as String).toLocal(),
    );
  }
}
