class DashboardData {
  final Map<String, num?> indicateurs;
  final Map<String, List<Map<String, dynamic>>> graphiques;

  const DashboardData({
    required this.indicateurs,
    required this.graphiques,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    final indicateurs = <String, num?>{};
    final brut = json['indicateurs'];
    if (brut is Map) {
      brut.forEach((k, v) => indicateurs[k.toString()] = v as num?);
    }

    final graphiques = <String, List<Map<String, dynamic>>>{};

    void lireListes(Map source) {
      source.forEach((k, v) {
        if (k != 'indicateurs' && v is List) {
          graphiques[k.toString()] = v
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      });
    }

    lireListes(json);
    final sousGraphiques = json['graphiques'];
    if (sousGraphiques is Map) lireListes(sousGraphiques);

    return DashboardData(indicateurs: indicateurs, graphiques: graphiques);
  }

  /// Texte à afficher dans une StatCard ("–" si la valeur est null).
  String texte(String cle, {String suffixe = ''}) {
    final v = indicateurs[cle];
    if (v == null) return '–';
    final propre = v == v.roundToDouble() ? v.toInt().toString() : v.toString();
    return '$propre$suffixe';
  }
}