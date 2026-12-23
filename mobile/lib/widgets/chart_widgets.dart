import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import '../core/formats.dart';

class BarreItem {
  final String label;
  final double? valeur;
  final String texte;

  const BarreItem({
    required this.label,
    required this.valeur,
    required this.texte,
  });

  /// Barre d'un taux en %, « – » sans séance terminée.
  BarreItem.taux(this.label, num? taux, {String? detail})
      : valeur = taux?.toDouble(),
        texte = detail == null
            ? formatTaux(taux)
            : '$detail\n${formatTaux(taux)}';
}

/// Barres horizontales, pour comparer des éléments au nom long.
class BarresHorizontales extends StatelessWidget {
  final String titre;
  final List<BarreItem> items;
  final double? max;

  const BarresHorizontales({
    super.key,
    required this.titre,
    required this.items,
    this.max,
  });

  @override
  Widget build(BuildContext context) {
    double maxVal = max ?? 1;
    if (max == null) {
      for (final i in items) {
        if ((i.valeur ?? 0) > maxVal) maxVal = i.valeur!;
      }
    }

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titre,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (items.isEmpty) const Text('Aucune donnée'),
            for (final i in items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    SizedBox(
                      width: 90,
                      child: Text(i.label,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12)),
                    ),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: ((i.valeur ?? 0) / maxVal).clamp(0.0, 1.0),
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 48,
                      child: Text(i.texte,
                          textAlign: TextAlign.end,
                          style: const TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Barres verticales, pour suivre une valeur dans le temps. Un appui sur une
/// barre affiche son texte.
class BarresVerticales extends StatelessWidget {
  final String titre;
  final List<BarreItem> items;
  final double? max;

  const BarresVerticales({
    super.key,
    required this.titre,
    required this.items,
    this.max,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titre,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            if (items.isEmpty)
              const Text('Aucune donnée')
            else
              SizedBox(height: 190, child: _graphique(context)),
          ],
        ),
      ),
    );
  }

  Widget _graphique(BuildContext context) {
    Widget etiquette(String texte) => Text(
          texte,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 10),
        );
    final plusHaute = items.fold(
        0.0, (m, i) => (i.valeur ?? 0) > m ? i.valeur! : m);
    final haut = max ?? (plusHaute < 4 ? 4.0 : plusHaute);
    final pas = (haut / 4).ceilToDouble();

    return BarChart(
      BarChartData(
        maxY: haut,
        minY: 0,
        borderData: FlBorderData(show: false),
        gridData: FlGridData(drawVerticalLine: false, horizontalInterval: pas),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            fitInsideVertically: true,
            fitInsideHorizontally: true,
            getTooltipItem: (_, i, _, _) => BarTooltipItem(
              items[i].texte,
              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: pas,
              getTitlesWidget: (v, _) => etiquette('${v.toInt()}'),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (v, _) => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: etiquette(items[v.toInt()].label),
              ),
            ),
          ),
        ),
        barGroups: [
          for (final (i, item) in items.indexed)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: item.valeur ?? 0,
                  width: 16,
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(4)),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
