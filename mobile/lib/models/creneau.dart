/// Créneau de l'emploi du temps, en heure locale.
class Creneau {
  static const _jours = ['lun.', 'mar.', 'mer.', 'jeu.', 'ven.', 'sam.', 'dim.'];

  /// 1 = lundi … 7 = dimanche, comme [DateTime.weekday].
  final int jour;

  /// « 08:00 »
  final String debut;
  final String fin;
  final String? salle;

  const Creneau({
    required this.jour,
    required this.debut,
    required this.fin,
    this.salle,
  });

  factory Creneau.fromJson(Map<String, dynamic> json) {
    return Creneau(
      jour: json['jour'] as int,
      debut: (json['heure_debut'] as String).substring(0, 5),
      fin: (json['heure_fin'] as String).substring(0, 5),
      salle: json['salle']?['nom'] as String?,
    );
  }

  /// « lun. 08:00 - 10:00, Salle A1 »
  String get texte =>
      '${_jours[jour - 1]} $debut - $fin${salle == null ? '' : ', $salle'}';

  /// Prochaine date de ce créneau. Celui d'aujourd'hui compte tant qu'il n'est
  /// pas terminé.
  ({DateTime debut, DateTime fin}) prochain(DateTime maintenant) {
    final decalage = (jour - maintenant.weekday) % 7;
    final cetteSemaine = _dates(maintenant, decalage);
    return cetteSemaine.fin.isAfter(maintenant)
        ? cetteSemaine
        : _dates(maintenant, decalage + 7);
  }

  ({DateTime debut, DateTime fin}) _dates(DateTime jour, int decalage) {
    DateTime a(String heure) {
      final [h, m] = heure.split(':').map(int.parse).toList();
      return DateTime(jour.year, jour.month, jour.day + decalage, h, m);
    }

    return (debut: a(debut), fin: a(fin));
  }
}
