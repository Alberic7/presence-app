import 'package:material_ui/material_ui.dart';
import '../../models/salle.dart';
import '../../services/gestion_service.dart';
import '../../widgets/dialogue_formulaire.dart';
import '../../widgets/dialogues.dart';
import '../../widgets/page_chargee.dart';

/// Seul le nom se saisit : le serveur donne à la salle la position de l'ENEAM.
class SallesScreen extends StatefulWidget {
  const SallesScreen({super.key});

  @override
  State<SallesScreen> createState() => _SallesScreenState();
}

class _SallesScreenState extends State<SallesScreen> {
  final _service = GestionService();

  Future<void> _formulaire(Future<void> Function() recharger,
      [Salle? existante]) async {
    var nom = existante?.nom ?? '';

    final ok = await DialogueFormulaire(
      titre: existante == null ? 'Nouvelle salle' : 'Modifier la salle',
      refus: const {'nom': 'Une salle porte déjà ce nom.'},
      champs: (_) => [
        TextFormField(
          initialValue: nom,
          maxLength: 255,
          decoration: const InputDecoration(
              labelText: 'Nom de la salle', counterText: ''),
          onChanged: (v) => nom = v,
          validator: obligatoire,
        ),
      ],
      onEnregistrer: () =>
          _service.enregistrerSalle(existante?.id, {'nom': nom.trim()}),
    ).ouvrir(context);

    if (ok) await recharger();
  }

  Future<void> _supprimer(Salle s, Future<void> Function() recharger) async {
    final ok = await confirmer(
        context, 'Supprimer la salle ?', '${s.nom} sera supprimée.');
    if (!ok || !mounted) return;
    if (await executer(context, () => _service.supprimerSalle(s.id),
        succes: 'Salle supprimée.')) {
      await recharger();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageChargee(
      titre: 'Salles',
      charger: _service.getSalles,
      bouton: (_, recharger) => FloatingActionButton(
        onPressed: () => _formulaire(recharger),
        tooltip: 'Nouvelle salle',
        child: const Icon(Icons.add),
      ),
      corps: (salles, recharger) => salles.isEmpty
          ? const ListeVide('Aucune salle.')
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
              itemCount: salles.length,
              itemBuilder: (_, i) {
                final s = salles[i];
                return Card(
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const Icon(Icons.meeting_room),
                    title: Text(s.nom),
                    onTap: () => _formulaire(recharger, s),
                    trailing: IconButton(
                      tooltip: 'Supprimer',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _supprimer(s, recharger),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
