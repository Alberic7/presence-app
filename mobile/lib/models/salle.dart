double? _enDouble(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}

class Salle {
  final int id;
  final String nom;
  final double? latitude;
  final double? longitude;
  final double? rayon;

  const Salle({
    required this.id,
    required this.nom,
    this.latitude,
    this.longitude,
    this.rayon,
  });

  factory Salle.fromJson(Map<String, dynamic> json) {
    return Salle(
      id: json['id'] as int,
      nom: (json['nom'] ?? '') as String,
      latitude: _enDouble(json['latitude']),
      longitude: _enDouble(json['longitude']),
      rayon: _enDouble(json['rayon']),
    );
  }

  /// Corps pour POST /salles et PUT /salles/{id} (nom seulement)
  Map<String, dynamic> toJson() => {'nom': nom};
}