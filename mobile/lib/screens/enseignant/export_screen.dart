import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/formats.dart';
import '../../models/seance.dart';
import '../../services/export_service.dart';
import '../../services/seance_service.dart';
import '../../widgets/dialogues.dart';
import '../../widgets/page_chargee.dart';

/// Séances terminées, avec leur liste de présences à consulter ou à exporter.
/// Page commune à l'enseignant et à l'administrateur : [espace] vaut
/// « enseignant » ou « admin ».
class ExportScreen extends StatefulWidget {
  final String espace;

  const ExportScreen({super.key, required this.espace});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  final _service = ExportService();

  /// Export en cours, pour ne pas le lancer deux fois.
  int? _seanceEnCours;

  Future<void> _exporter(Seance seance, FormatExport format) async {
    setState(() => _seanceEnCours = seance.id);
    var enregistre = false;
    final ok = await executer(
      context,
      () async => enregistre = await _service.exporter(seance, format),
    );
    if (!mounted) return;
    setState(() => _seanceEnCours = null);
    if (ok && enregistre) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Fichier enregistré.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageChargee(
      titre: 'Séances terminées',
      charger: SeanceService().getTerminees,
      corps: (seances, _) => seances.isEmpty
          ? const ListeVide('Aucune séance terminée pour le moment.')
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: seances.length,
              itemBuilder: (_, i) => _carte(seances[i]),
            ),
    );
  }

  Widget _carte(Seance s) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.titre,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              formatCreneau(s.debut, s.fin),
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => context
                      .push('/${widget.espace}/seances/${s.id}/presences'),
                  icon: const Icon(Icons.people_outline),
                  label: const Text('Présences'),
                ),
                for (final format in FormatExport.values)
                  FilledButton.tonal(
                    onPressed: _seanceEnCours == null
                        ? () => _exporter(s, format)
                        : null,
                    child: Text(format.name.toUpperCase()),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
