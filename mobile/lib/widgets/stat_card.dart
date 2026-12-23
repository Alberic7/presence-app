import 'package:material_ui/material_ui.dart';

class StatCard extends StatelessWidget {
  final String titre;
  final String valeur;
  final IconData icone;
  final Color couleur;

  const StatCard({
    super.key,
    required this.titre,
    required this.valeur,
    required this.icone,
    this.couleur = Colors.indigo,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: couleur.withValues(alpha: 0.15),
              child: Icon(icone, color: couleur),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(valeur,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                  Text(titre, style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cartes rangées deux par deux, de même hauteur sur une ligne.
class GrilleStats extends StatelessWidget {
  final List<StatCard> cartes;

  const GrilleStats(this.cartes, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < cartes.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: cartes[i]),
                  if (i + 1 < cartes.length) ...[
                    const SizedBox(width: 12),
                    Expanded(child: cartes[i + 1]),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}
