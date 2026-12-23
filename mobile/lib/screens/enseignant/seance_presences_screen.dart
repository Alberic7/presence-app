import 'package:material_ui/material_ui.dart';
import '../../data/donnees_factices.dart';
import '../../widgets/presence_tile.dart';
import '../../widgets/stat_card.dart';

class SeancePresencesScreen extends StatelessWidget {
  final int seanceId;

  const SeancePresencesScreen({super.key, this.seanceId = 1});

  String _heure(String? iso) {
    if (iso == null) return '–';
    final d = DateTime.parse(iso).toLocal();
    return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    // TODO: remplacer par GET /seances/{id}/presences (seance_service)
    final data = presencesSeanceFactice;
    final seance = data['seance'] as Map<String, dynamic>;
    final etudiants =
        (data['etudiants'] as List).cast<Map<String, dynamic>>();
    final total = (data['total'] as num).toInt();
    final presents = (data['presents'] as num).toInt();

    return Scaffold(
      appBar: AppBar(title: Text(seance['cours'] as String)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          StatCard(
              titre: 'Présents',
              valeur: '$presents / $total',
              icone: Icons.check_circle,
              couleur: Colors.green),
          StatCard(
              titre: 'Absents',
              valeur: '${total - presents}',
              icone: Icons.cancel,
              couleur: Colors.red),
          const SizedBox(height: 8),
          for (final e in etudiants)
            PresenceTile(
              nomEtudiant: e['nom'] as String,
              heure: _heure(e['pointee_a'] as String?),
              statut: (e['present'] as bool) ? 'valide' : 'absent',
            ),
        ],
      ),
    );
  }
}