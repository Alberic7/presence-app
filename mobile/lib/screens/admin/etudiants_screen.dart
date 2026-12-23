import 'package:material_ui/material_ui.dart';
import '../../data/donnees_factices.dart';
import '../../models/cours.dart';
import '../../models/etudiant.dart';
import '../../widgets/dialogues.dart';

class EtudiantsScreen extends StatefulWidget {
  const EtudiantsScreen({super.key});

  @override
  State<EtudiantsScreen> createState() => _EtudiantsScreenState();
}

class _EtudiantsScreenState extends State<EtudiantsScreen> {
  late List<Etudiant> _etudiants;
  late List<Cours> _cours;
  int _prochainId = 1000;

  @override
  void initState() {
    super.initState();
    // TODO: GET /etudiants et GET /cours (gestion_service)
    _etudiants = etudiantsFactices.map(Etudiant.fromJson).toList();
    _cours = coursFactices.map(Cours.fromJson).toList();
  }

  Future<void> _formulaire({Etudiant? existant}) async {
    final nom = TextEditingController(text: existant?.name ?? '');
    final email = TextEditingController(text: existant?.email ?? '');
    final motDePasse = TextEditingController();
    final selection = <int>{...(existant?.coursIds ?? <int>[])};
    final cle = GlobalKey<FormState>();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(
              existant == null ? 'Nouvel étudiant' : 'Modifier l\'étudiant'),
          content: Form(
            key: cle,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: nom,
                    decoration: const InputDecoration(labelText: 'Nom'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Obligatoire' : null,
                  ),
                  TextFormField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'E-mail'),
                    validator: (v) => (v == null || !v.contains('@'))
                        ? 'E-mail invalide'
                        : null,
                  ),
                  TextFormField(
                    controller: motDePasse,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: existant == null
                          ? 'Mot de passe'
                          : 'Nouveau mot de passe (facultatif)',
                    ),
                    validator: (v) {
                      final vide = v == null || v.isEmpty;
                      if (existant == null && vide) return 'Obligatoire';
                      if (!vide && v.length < 8) return '8 caractères au moins';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text('Cours suivis',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  for (final c in _cours)
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      value: selection.contains(c.id),
                      title: Text('${c.code} – ${c.intitule}'),
                      onChanged: (v) => setD(() {
                        if (v == true) {
                          selection.add(c.id);
                        } else {
                          selection.remove(c.id);
                        }
                      }),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Annuler')),
            FilledButton(
              onPressed: () {
                if (cle.currentState!.validate()) Navigator.pop(ctx, true);
              },
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );

    if (ok != true) return;

    final e = Etudiant(
      id: existant?.id ?? _prochainId++,
      name: nom.text.trim(),
      email: email.text.trim(),
      coursIds: selection.toList()..sort(),
    );

    // TODO: POST /etudiants ou PUT /etudiants/{id}
    //       avec e.toJson(password: motDePasse.text)
    setState(() {
      if (existant == null) {
        _etudiants.add(e);
      } else {
        final i = _etudiants.indexWhere((x) => x.id == existant.id);
        _etudiants[i] = e;
      }
    });
  }

  Future<void> _supprimer(Etudiant e) async {
    final ok = await confirmer(
        context, 'Supprimer l\'étudiant ?', '${e.name} sera supprimé.');
    if (!ok) return;
    // TODO: DELETE /etudiants/{id} (409 si l'étudiant a des présences)
    setState(() => _etudiants.removeWhere((x) => x.id == e.id));
  }

  Future<void> _detacher(Etudiant e) async {
    final ok = await confirmer(
      context,
      'Détacher le téléphone ?',
      'Le prochain téléphone sur lequel ${e.name} se connectera sera enregistré à la place.',
    );
    if (!ok || !mounted) return;
    // TODO: DELETE /users/{id}/appareil
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Téléphone détaché')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Étudiants')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _formulaire(),
        child: const Icon(Icons.add),
      ),
      body: _etudiants.isEmpty
          ? const Center(child: Text('Aucun étudiant'))
          : ListView.builder(
              itemCount: _etudiants.length,
              itemBuilder: (context, i) {
                final e = _etudiants[i];
                return ListTile(
                  title: Text(e.name),
                  subtitle: Text('${e.email} • ${e.coursIds.length} cours'),
                  onTap: () => _formulaire(existant: e),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Détacher le téléphone',
                        icon: const Icon(Icons.phonelink_erase),
                        onPressed: () => _detacher(e),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _supprimer(e),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}