import 'package:material_ui/material_ui.dart';
import '../../models/cours.dart';
import '../../models/etudiant.dart';
import '../../services/gestion_service.dart';
import '../../widgets/dialogue_formulaire.dart';
import '../../widgets/dialogues.dart';
import '../../widgets/page_chargee.dart';

typedef _Donnees = ({List<Etudiant> etudiants, List<Cours> cours});

class EtudiantsScreen extends StatefulWidget {
  const EtudiantsScreen({super.key});

  @override
  State<EtudiantsScreen> createState() => _EtudiantsScreenState();
}

class _EtudiantsScreenState extends State<EtudiantsScreen> {
  final _service = GestionService();

  Future<_Donnees> _charger() async => (
        etudiants: await _service.getEtudiants(),
        cours: await _service.getCours(),
      );

  Future<void> _formulaire(
    List<Cours> cours,
    Future<void> Function() recharger, [
    Etudiant? existant,
  ]) async {
    var nom = existant?.name ?? '';
    var email = existant?.email ?? '';
    var motDePasse = '';
    final selection = {...?existant?.coursIds};

    final ok = await DialogueFormulaire(
      titre: existant == null ? 'Nouvel étudiant' : 'Modifier l\'étudiant',
      refus: const {
        'email': 'Cette adresse e-mail est invalide ou déjà utilisée.',
      },
      champs: (rafraichir) => [
        TextFormField(
          initialValue: nom,
          maxLength: 255,
          decoration: const InputDecoration(labelText: 'Nom', counterText: ''),
          onChanged: (v) => nom = v,
          validator: obligatoire,
        ),
        TextFormField(
          initialValue: email,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'E-mail'),
          onChanged: (v) => email = v,
          validator: (v) => v!.contains('@') ? null : 'E-mail invalide',
        ),
        TextFormField(
          obscureText: true,
          maxLength: 72,
          decoration: InputDecoration(
            labelText: existant == null
                ? 'Mot de passe'
                : 'Nouveau mot de passe (facultatif)',
            counterText: '',
          ),
          onChanged: (v) => motDePasse = v,
          validator: (v) {
            if (v!.isEmpty) return existant == null ? 'Obligatoire' : null;
            return v.length < 8 ? '8 caractères au moins' : null;
          },
        ),
        const SizedBox(height: 16),
        const Text('Cours suivis',
            style: TextStyle(fontWeight: FontWeight.bold)),
        if (cours.isEmpty) const Text('Aucun cours pour le moment.'),
        for (final c in cours)
          CheckboxListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            value: selection.contains(c.id),
            title: Text(c.titre),
            onChanged: (coche) {
              coche! ? selection.add(c.id) : selection.remove(c.id);
              rafraichir();
            },
          ),
      ],
      onEnregistrer: () => _service.enregistrerEtudiant(existant?.id, {
        'name': nom.trim(),
        'email': email.trim(),
        if (motDePasse.isNotEmpty) 'password': motDePasse,
        // Remplace toutes les inscriptions de l'étudiant.
        'cours_ids': selection.toList()..sort(),
      }),
    ).ouvrir(context);

    if (ok) await recharger();
  }

  Future<void> _supprimer(Etudiant e, Future<void> Function() recharger) async {
    final ok = await confirmer(
        context, 'Supprimer l\'étudiant ?', '${e.name} sera supprimé.');
    if (!ok || !mounted) return;
    if (await executer(context, () => _service.supprimerEtudiant(e.id),
        succes: 'Étudiant supprimé.')) {
      await recharger();
    }
  }

  Future<void> _detacher(Etudiant e) async {
    final ok = await confirmer(
      context,
      'Détacher le téléphone ?',
      'Le prochain téléphone sur lequel ${e.name} se connectera sera enregistré à la place.',
    );
    if (!ok || !mounted) return;
    await executer(context, () => _service.detacherTelephone(e.id),
        succes: 'Téléphone détaché.');
  }

  @override
  Widget build(BuildContext context) {
    return PageChargee(
      titre: 'Étudiants',
      charger: _charger,
      bouton: (donnees, recharger) => FloatingActionButton(
        onPressed: () => _formulaire(donnees.cours, recharger),
        tooltip: 'Nouvel étudiant',
        child: const Icon(Icons.add),
      ),
      corps: (donnees, recharger) => donnees.etudiants.isEmpty
          ? const ListeVide('Aucun étudiant.')
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
              itemCount: donnees.etudiants.length,
              itemBuilder: (_, i) {
                final e = donnees.etudiants[i];
                return Card(
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(e.name,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${e.email}\n${e.coursIds.length} cours'),
                    onTap: () => _formulaire(donnees.cours, recharger, e),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Détacher le téléphone',
                          icon: const Icon(Icons.phonelink_erase),
                          onPressed: () => _detacher(e),
                        ),
                        IconButton(
                          tooltip: 'Supprimer',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _supprimer(e, recharger),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
