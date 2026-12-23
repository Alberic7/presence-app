import 'package:material_ui/material_ui.dart';
import '../../data/donnees_factices.dart';
import '../../models/cours.dart';
import '../../widgets/dialogues.dart';

class CoursScreen extends StatefulWidget {
  const CoursScreen({super.key});

  @override
  State<CoursScreen> createState() => _CoursScreenState();
}

class _CoursScreenState extends State<CoursScreen> {
  late List<Cours> _cours;
  late List<Map<String, dynamic>> _filieres;
  late List<Map<String, dynamic>> _enseignants;
  int _prochainId = 1000;

  @override
  void initState() {
    super.initState();
    // TODO: GET /cours, GET /filieres, GET /enseignants (gestion_service)
    _cours = coursFactices.map(Cours.fromJson).toList();
    _filieres = filieresFactices.map((e) => Map<String, dynamic>.from(e)).toList();
    _enseignants =
        enseignantsFactices.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  String? _lire(List<Map<String, dynamic>> liste, int? id, String cle) {
    for (final e in liste) {
      if (e['id'] == id) return e[cle] as String?;
    }
    return null;
  }

  Future<void> _formulaire({Cours? existant}) async {
    final code = TextEditingController(text: existant?.code ?? '');
    final intitule = TextEditingController(text: existant?.intitule ?? '');
    int? filiereId = existant?.filiereId;
    int? enseignantId = existant?.enseignantId;
    final cle = GlobalKey<FormState>();

    String? obligatoire(String? v) =>
        (v == null || v.trim().isEmpty) ? 'Obligatoire' : null;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existant == null ? 'Nouveau cours' : 'Modifier le cours'),
        content: Form(
          key: cle,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: code,
                  decoration: const InputDecoration(labelText: 'Code'),
                  validator: obligatoire,
                ),
                TextFormField(
                  controller: intitule,
                  decoration: const InputDecoration(labelText: 'Intitulé'),
                  validator: obligatoire,
                ),
                DropdownButtonFormField<int>(
                  initialValue: filiereId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Filière'),
                  items: [
                    for (final f in _filieres)
                      DropdownMenuItem(
                          value: f['id'] as int,
                          child: Text(f['nom'] as String)),
                  ],
                  onChanged: (v) => filiereId = v,
                  validator: (v) => v == null ? 'Obligatoire' : null,
                ),
                DropdownButtonFormField<int>(
                  initialValue: enseignantId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Enseignant'),
                  items: [
                    for (final e in _enseignants)
                      DropdownMenuItem(
                          value: e['id'] as int,
                          child: Text(e['name'] as String)),
                  ],
                  onChanged: (v) => enseignantId = v,
                  validator: (v) => v == null ? 'Obligatoire' : null,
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
    );

    if (ok != true) return;

    final c = Cours(
      id: existant?.id ?? _prochainId++,
      code: code.text.trim(),
      intitule: intitule.text.trim(),
      filiereId: filiereId,
      filiereNom: _lire(_filieres, filiereId, 'nom'),
      enseignantId: enseignantId,
      enseignantNom: _lire(_enseignants, enseignantId, 'name'),
    );

    // TODO: POST /cours ou PUT /cours/{id} avec c.toJson()
    setState(() {
      if (existant == null) {
        _cours.add(c);
      } else {
        final i = _cours.indexWhere((x) => x.id == existant.id);
        _cours[i] = c;
      }
    });
  }

  Future<void> _supprimer(Cours c) async {
    final ok = await confirmer(context, 'Supprimer le cours ?',
        '${c.code} – ${c.intitule} sera supprimé.');
    if (!ok) return;
    // TODO: DELETE /cours/{id} (409 si le cours a déjà des séances)
    setState(() => _cours.removeWhere((x) => x.id == c.id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cours')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _formulaire(),
        child: const Icon(Icons.add),
      ),
      body: _cours.isEmpty
          ? const Center(child: Text('Aucun cours'))
          : ListView.builder(
              itemCount: _cours.length,
              itemBuilder: (context, i) {
                final c = _cours[i];
                return ListTile(
                  title: Text('${c.code} – ${c.intitule}'),
                  subtitle: Text(
                      '${c.filiereNom ?? '-'} • ${c.enseignantNom ?? '-'}'),
                  onTap: () => _formulaire(existant: c),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _supprimer(c),
                  ),
                );
              },
            ),
    );
  }
}