import 'package:material_ui/material_ui.dart';
import '../../data/donnees_factices.dart';
import '../../models/salle.dart';
import '../../widgets/dialogues.dart';

class SallesScreen extends StatefulWidget {
  const SallesScreen({super.key});

  @override
  State<SallesScreen> createState() => _SallesScreenState();
}

class _SallesScreenState extends State<SallesScreen> {
  late List<Salle> _salles;
  int _prochainId = 1000;

  @override
  void initState() {
    super.initState();
    // TODO: GET /salles (gestion_service)
    _salles = sallesFactices.map(Salle.fromJson).toList();
  }

  Future<void> _formulaire({Salle? existante}) async {
    final nom = TextEditingController(text: existante?.nom ?? '');
    final cle = GlobalKey<FormState>();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existante == null ? 'Nouvelle salle' : 'Modifier la salle'),
        content: Form(
          key: cle,
          child: TextFormField(
            controller: nom,
            decoration: const InputDecoration(labelText: 'Nom de la salle'),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Obligatoire' : null,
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

    final s = Salle(
      id: existante?.id ?? _prochainId++,
      nom: nom.text.trim(),
      latitude: existante?.latitude ?? 6.3643,
      longitude: existante?.longitude ?? 2.4085,
      rayon: existante?.rayon ?? 120,
    );

    // TODO: POST /salles ou PUT /salles/{id} avec s.toJson()
    setState(() {
      if (existante == null) {
        _salles.add(s);
      } else {
        final i = _salles.indexWhere((x) => x.id == existante.id);
        _salles[i] = s;
      }
    });
  }

  Future<void> _supprimer(Salle s) async {
    final ok = await confirmer(
        context, 'Supprimer la salle ?', '${s.nom} sera supprimée.');
    if (!ok) return;
    // TODO: DELETE /salles/{id}
    setState(() => _salles.removeWhere((x) => x.id == s.id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Salles')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _formulaire(),
        child: const Icon(Icons.add),
      ),
      body: _salles.isEmpty
          ? const Center(child: Text('Aucune salle'))
          : ListView.builder(
              itemCount: _salles.length,
              itemBuilder: (context, i) {
                final s = _salles[i];
                return ListTile(
                  leading: const Icon(Icons.meeting_room),
                  title: Text(s.nom),
                  subtitle: Text(
                      'Zone : ${s.rayon?.toStringAsFixed(0) ?? '-'} m autour de l\'ENEAM'),
                  onTap: () => _formulaire(existante: s),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _supprimer(s),
                  ),
                );
              },
            ),
    );
  }
}