import 'package:material_ui/material_ui.dart';
import '../../core/formats.dart';
import '../../services/seance_service.dart';
import '../../widgets/page_chargee.dart';
import '../../widgets/presence_tile.dart';
import '../../widgets/stat_card.dart';

/// Présences d'une séance, actualisées toutes les 10 secondes.
class SeancePresencesScreen extends StatelessWidget {
  final int seanceId;

  const SeancePresencesScreen({super.key, required this.seanceId});

  @override
  Widget build(BuildContext context) {
    return PageChargee(
      titre: 'Présences',
      charger: () => SeanceService().getPresences(seanceId),
      intervalle: const Duration(seconds: 10),
      corps: (seance, _) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            seance.cours,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            formatCreneau(seance.debut, seance.fin),
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 15),
          GrilleStats([
            StatCard(
              titre: 'Présents',
              valeur: '${seance.presents} / ${seance.total}',
              icone: Icons.check_circle,
              couleur: Colors.green,
            ),
            StatCard(
              titre: 'Absents',
              valeur: '${seance.total - seance.presents}',
              icone: Icons.cancel,
              couleur: Colors.red,
            ),
          ]),
          for (final e in seance.etudiants)
            PresenceTile(
              nomEtudiant: e.nom,
              heure: e.pointeeA == null
                  ? 'Pas de pointage'
                  : 'Pointé à ${formatHeure(e.pointeeA!)}',
              statut: e.pointeeA == null ? 'absent' : 'valide',
            ),
        ],
      ),
    );
  }
}
