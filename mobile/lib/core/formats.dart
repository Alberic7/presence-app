String _deux(int n) => n.toString().padLeft(2, '0');

/// 22/12/2026
String formatDate(DateTime d) => '${_deux(d.day)}/${_deux(d.month)}/${d.year}';

/// 22/12
String formatJour(DateTime d) => '${_deux(d.day)}/${_deux(d.month)}';

/// 22/12/2026, 08:00 - 10:00
String formatCreneau(DateTime debut, DateTime fin) =>
    '${formatDate(debut)}, ${formatHeure(debut)} - ${formatHeure(fin)}';

/// 08:05
String formatHeure(DateTime d) => '${_deux(d.hour)}:${_deux(d.minute)}';

/// 85 %, ou – tant qu'aucune séance n'est terminée.
String formatTaux(num? taux) {
  if (taux == null) return '–';
  final entier = taux == taux.roundToDouble();
  return '${entier ? taux.toInt() : taux} %';
}
