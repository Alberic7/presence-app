import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../services/import_service.dart';

class ImportScreen extends StatefulWidget {
  const ImportScreen({super.key});

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen> {
  static const _colonnes = [
    'code_cours',
    'intitulé',
    'filière',
    'enseignant_email',
    'jour',
    'heure_début',
    'heure_fin',
    'salle',
  ];

  final _service = ImportService();
  PlatformFile? _fichier;
  bool _envoi = false;
  int? _lignes;
  List<String> _erreurs = [];

  Future<void> _choisir() async {
    try {
      final fichier = await _service.choisir();
      if (fichier == null || !mounted) return;
      setState(() {
        _fichier = fichier;
        _lignes = null;
        _erreurs = [];
      });
    } catch (e) {
      if (mounted) setState(() => _erreurs = ImportService.erreurs(e));
    }
  }

  Future<void> _envoyer() async {
    setState(() {
      _envoi = true;
      _lignes = null;
      _erreurs = [];
    });

    try {
      final lignes = await _service.envoyer(_fichier!);
      if (!mounted) return;
      setState(() {
        _lignes = lignes;
        _fichier = null;
      });
    } catch (e) {
      if (mounted) setState(() => _erreurs = ImportService.erreurs(e));
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FC),
      appBar: AppBar(
        title: const Text('Import de l\'emploi du temps'),
        backgroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _carte([
            const Text('Colonnes attendues',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Sur la première ligne du fichier CSV ou XLSX :'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final c in _colonnes)
                  Chip(label: Text(c), visualDensity: VisualDensity.compact),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Les enseignants et les salles doivent déjà exister. '
              'Exemple de jour : lundi. Exemple d\'heure : 08:00.',
              style: TextStyle(color: Colors.grey),
            ),
          ]),
          OutlinedButton.icon(
            onPressed: _envoi ? null : _choisir,
            icon: const Icon(Icons.attach_file),
            label: Text(
              _fichier?.name ?? 'Choisir un fichier',
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _fichier == null || _envoi ? null : _envoyer,
            icon: const Icon(Icons.upload_file),
            label: Text(_envoi ? 'Import en cours…' : 'Importer'),
          ),
          const SizedBox(height: 20),
          if (_lignes != null)
            _carte([
              Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Emploi du temps importé : '
                        '$_lignes ligne${_lignes! > 1 ? 's' : ''}.'),
                  ),
                ],
              ),
            ]),
          if (_erreurs.isNotEmpty)
            _carte([
              const Text('Rien n\'a été enregistré',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              for (final e in _erreurs)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    e,
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
            ]),
        ],
      ),
    );
  }

  Widget _carte(List<Widget> contenu) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: contenu,
        ),
      ),
    );
  }
}
