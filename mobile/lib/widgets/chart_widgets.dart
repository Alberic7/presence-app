import 'package:material_ui/material_ui.dart';

class BarreItem {
  final String label;
  final double? valeur;
  final String texte;

  const BarreItem({
    required this.label,
    required this.valeur,
    required this.texte,
  });
}

/// Barres horizontales simples (sans package).
/// TODO: remplacer ou compléter par fl_chart quand il sera ajouté.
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