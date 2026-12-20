import 'package:flutter/material.dart';
import '../../data/donnees_factices.dart';
import '../../widgets/presence_tile.dart';
import '../../widgets/stat_card.dart';

class SeancePresencesScreen extends StatelessWidget {
  final int seanceId;
  final String titre;

  const SeancePresencesScreen({
    super.key,
    this.seanceId = 1,
    this.titre = 'Présences',
  });

  String _heure(String iso) {
    final d = DateTime.parse(iso).toLocal();
    return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    // TODO: remplacer par GET /seances/{id}/presences (route à faire par Albéric)
    final presences = presencesFactices;
    final suspects = presences.where((p) => p['statut'] == 'suspect').length;

    return Scaffold(
      appBar: AppBar(title: Text(titre)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          StatCard(
              titre: 'Présents',
              valeur: '${presences.length - suspects}',
              icone: Icons.check_circle,
              couleur: Colors.green),
          StatCard(
              titre: 'Pointages suspects',
              valeur: '$suspects',
              icone: Icons.warning_amber_rounded,
              couleur: Colors.orange),
          const SizedBox(height: 8),
          for (final p in presences)
            PresenceTile(
              nomEtudiant: p['nom'] as String,
              heure: _heure(p['pointee_a'] as String),
              statut: p['statut'] as String,
              motif: p['motif'] as String?,
            ),
        ],
      ),
    );
  }
}