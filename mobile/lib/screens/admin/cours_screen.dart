import 'package:material_ui/material_ui.dart';
import '../../models/cours.dart';
import '../../services/gestion_service.dart';
import '../../widgets/dialogue_formulaire.dart';
import '../../widgets/dialogues.dart';
import '../../widgets/page_chargee.dart';

typedef _Donnees = ({
  List<Cours> cours,
  List<Choix> filieres,
  List<Choix> enseignants,
});

class CoursScreen extends StatefulWidget {
  const CoursScreen({super.key});

  @override
  State<CoursScreen> createState() => _CoursScreenState();
}

class _CoursScreenState extends State<CoursScreen> {
  final _service = GestionService();

  Future<_Donnees> _charger() async => (
        cours: await _service.getCours(),
        filieres: await _service.getFilieres(),
        enseignants: await _service.getEnseignants(),
      );

  Future<void> _formulaire(
    _Donnees donnees,
    Future<void> Function() recharger, [
    Cours? existant,
  ]) async {
    var code = existant?.code ?? '';
    var intitule = existant?.intitule ?? '';
    var filiereId = existant?.filiereId;
    var enseignantId = existant?.enseignantId;

    final ok = await DialogueFormulaire(
      titre: existant == null ? 'Nouveau cours' : 'Modifier le cours',
      refus: const {'code': 'Ce code est déjà utilisé par un autre cours.'},
      champs: (_) => [
        TextFormField(
          initialValue: code,
          maxLength: 30,
          decoration: const InputDecoration(labelText: 'Code', counterText: ''),
          onChanged: (v) => code = v,
          validator: obligatoire,
        ),
        TextFormField(
          initialValue: intitule,
          maxLength: 255,
          decoration:
              const InputDecoration(labelText: 'Intitulé', counterText: ''),
          onChanged: (v) => intitule = v,
          validator: obligatoire,
        ),
        _liste('Filière', donnees.filieres, filiereId, (v) => filiereId = v),
        _liste('Enseignant', donnees.enseignants, enseignantId,
            (v) => enseignantId = v),
      ],
      onEnregistrer: () => _service.enregistrerCours(existant?.id, {
        'code': code.trim(),
        'intitule': intitule.trim(),
        'filiere_id': filiereId,
        'enseignant_id': enseignantId,
      }),
    ).ouvrir(context);

    if (ok) await recharger();
  }

  Widget _liste(String titre, List<Choix> choix, int? valeur,
      ValueChanged<int?> onChanged) {
    return DropdownButtonFormField<int>(
      initialValue: valeur,
      isExpanded: true,
      decoration: InputDecoration(labelText: titre),
      items: [
        for (final c in choix)
          DropdownMenuItem(
            value: c.id,
            child: Text(c.nom, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: onChanged,
      validator: obligatoire,
    );
  }

  Future<void> _supprimer(Cours c, Future<void> Function() recharger) async {
    final ok = await confirmer(
        context, 'Supprimer le cours ?', '${c.titre} sera supprimé.');
    if (!ok || !mounted) return;
    if (await executer(context, () => _service.supprimerCours(c.id),
        succes: 'Cours supprimé.')) {
      await recharger();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageChargee(
      titre: 'Cours',
      charger: _charger,
      bouton: (donnees, recharger) => FloatingActionButton(
        onPressed: () => _formulaire(donnees, recharger),
        tooltip: 'Nouveau cours',
        child: const Icon(Icons.add),
      ),
      corps: (donnees, recharger) => donnees.cours.isEmpty
          ? const ListeVide('Aucun cours. Ajoute-les ou importe l\'emploi du temps.')
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
              itemCount: donnees.cours.length,
              itemBuilder: (_, i) {
                final c = donnees.cours[i];
                return Card(
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(c.titre,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text([
                      '${c.filiereNom ?? '–'} • ${c.enseignantNom ?? '–'}',
                      for (final creneau in c.creneaux) creneau.texte,
                    ].join('\n')),
                    onTap: () => _formulaire(donnees, recharger, c),
                    trailing: IconButton(
                      tooltip: 'Supprimer',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _supprimer(c, recharger),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
