class UserModel {
  final int? id;
  final String nom;
  final String prenom;
  final String email;
  final String? pseudo;
  final String? role;
  final String? matricule;

  const UserModel({
    this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    this.pseudo,
    this.role,
    this.matricule,
  });

  String get fullName => '$prenom $nom'.trim();

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: _toInt(json['id']),
      nom: json['nom']?.toString() ?? '',
      prenom: json['prenom']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      pseudo: json['pseudo']?.toString(),
      role: json['role']?.toString(),
      matricule: json['matricule']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'pseudo': pseudo,
      'role': role,
      'matricule': matricule,
    };
  }
}

class SeanceModel {
  final int id;
  final String? cours;
  final String? salle;
  final String? enseignant;
  final String? statut;
  final DateTime? date;
  final String? heureDebut;
  final String? heureFin;

  const SeanceModel({
    required this.id,
    this.cours,
    this.salle,
    this.enseignant,
    this.statut,
    this.date,
    this.heureDebut,
    this.heureFin,
  });

  factory SeanceModel.fromJson(Map<String, dynamic> json) {
    final coursData = json['cours'];
    final salleData = json['salle'];
    final enseignantData = json['enseignant'];

    return SeanceModel(
      id: _toInt(json['id']) ?? 0,
      cours: coursData is Map
          ? (coursData['intitule'] ?? coursData['nom'])?.toString()
          : coursData?.toString() ?? json['intitule']?.toString(),
      salle: salleData is Map
          ? salleData['nom']?.toString()
          : salleData?.toString(),
      enseignant: enseignantData is Map
          ? '${enseignantData['prenom'] ?? ''} ${enseignantData['nom'] ?? ''}'
              .trim()
          : enseignantData?.toString(),
      statut: json['statut']?.toString(),
      date: _toDate(json['date'] ?? json['date_seance']),
      heureDebut: json['heure_debut']?.toString(),
      heureFin: json['heure_fin']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cours': cours,
      'salle': salle,
      'enseignant': enseignant,
      'statut': statut,
      'date': date?.toIso8601String(),
      'heure_debut': heureDebut,
      'heure_fin': heureFin,
    };
  }
}

class PresenceModel {
  final int? id;
  final int? seanceId;
  final String? cours;
  final String? statut;
  final DateTime? datePointage;

  const PresenceModel({
    this.id,
    this.seanceId,
    this.cours,
    this.statut,
    this.datePointage,
  });

  factory PresenceModel.fromJson(Map<String, dynamic> json) {
    final seanceData = json['seance'];

    return PresenceModel(
      id: _toInt(json['id']),
      seanceId: _toInt(
        json['seance_id'] ??
            (seanceData is Map ? seanceData['id'] : null),
      ),
      cours: seanceData is Map
          ? (seanceData['cours'] is Map
                  ? seanceData['cours']['intitule']
                  : seanceData['cours'])
              ?.toString()
          : json['cours']?.toString(),
      statut: json['statut']?.toString(),
      datePointage: _toDate(
        json['date_pointage'] ?? json['created_at'],
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'seance_id': seanceId,
      'cours': cours,
      'statut': statut,
      'date_pointage': datePointage?.toIso8601String(),
    };
  }
}

int? _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

DateTime? _toDate(dynamic value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}