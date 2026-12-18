class Cours {
  final int id;
  final String code;
  final String intitule;
  final int? filiereId;
  final String? filiereNom;
  final int? enseignantId;
  final String? enseignantNom;

  const Cours({
    required this.id,
    required this.code,
    required this.intitule,
    this.filiereId,
    this.filiereNom,
    this.enseignantId,
    this.enseignantNom,
  });

  factory Cours.fromJson(Map<String, dynamic> json) {
    final filiere = json['filiere'];
    final enseignant = json['enseignant'];

    return Cours(
      id: json['id'] as int,
      code: (json['code'] ?? '') as String,
      intitule: (json['intitule'] ?? '') as String,
      filiereId: json['filiere_id'] as int? ??
          (filiere is Map ? filiere['id'] as int? : null),
      filiereNom: filiere is Map ? filiere['nom'] as String? : null,
      enseignantId: json['enseignant_id'] as int? ??
          (enseignant is Map ? enseignant['id'] as int? : null),
      enseignantNom: enseignant is Map ? enseignant['name'] as String? : null,
    );
  }

  /// Corps à envoyer pour POST /cours et PUT /cours/{id}
  Map<String, dynamic> toJson() => {
        'code': code,
        'intitule': intitule,
        'filiere_id': filiereId,
        'enseignant_id': enseignantId,
      };
}