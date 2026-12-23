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

    final graphiques = <String, List<Map<String, dynamic>>>{
      for (final MapEntry(:key, :value) in json.entries)
        if (value is List) key: value.cast<Map<String, dynamic>>(),
    };

    return DashboardData(indicateurs: indicateurs, graphiques: graphiques);
  }

  /// Texte à afficher dans une StatCard ("–" si la valeur est null).
  String texte(String cle) => '${indicateurs[cle] ?? '–'}';

  List<Map<String, dynamic>> liste(String cle) => graphiques[cle] ?? const [];
}
