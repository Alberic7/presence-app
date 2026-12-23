/// Réponse de GET /seances/{id}/presences : tous les inscrits, présents ou non.
class PresencesSeance {
  final String cours;
  final DateTime debut;
  final DateTime fin;
  final int total;
  final int presents;
  final List<LignePresence> etudiants;

  const PresencesSeance({
    required this.cours,
    required this.debut,
    required this.fin,
    required this.total,
    required this.presents,
    required this.etudiants,
  });

  factory PresencesSeance.fromJson(Map<String, dynamic> json) {
    final seance = json['seance'] as Map<String, dynamic>;

    return PresencesSeance(
      cours: seance['cours'] as String,
      debut: DateTime.parse(seance['debut'] as String).toLocal(),
      fin: DateTime.parse(seance['fin'] as String).toLocal(),
      total: json['total'] as int,
      presents: json['presents'] as int,
      etudiants: [
        for (final e in json['etudiants'] as List)
          LignePresence.fromJson(e as Map<String, dynamic>),
      ],
    );
  }
}

class LignePresence {
  final String nom;

  /// Heure du pointage, ou null si l'étudiant est absent.
  final DateTime? pointeeA;

  const LignePresence({required this.nom, this.pointeeA});

  factory LignePresence.fromJson(Map<String, dynamic> json) {
    final pointeeA = json['pointee_a'] as String?;
    return LignePresence(
      nom: json['nom'] as String,
      pointeeA: pointeeA == null ? null : DateTime.parse(pointeeA).toLocal(),
    );
  }
}
