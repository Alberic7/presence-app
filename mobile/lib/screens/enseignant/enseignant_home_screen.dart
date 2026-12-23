import 'package:material_ui/material_ui.dart';
import '../../data/donnees_factices.dart';

class EnseignantHomeScreen extends StatefulWidget {
  const EnseignantHomeScreen({super.key});

  @override
  State<EnseignantHomeScreen> createState() => _EnseignantHomeScreenState();
}

class _EnseignantHomeScreenState extends State<EnseignantHomeScreen> {
  late List<Map<String, dynamic>> _seances;

  @override
  void initState() {
    super.initState();
    // TODO: remplacer par GET /seances (seance_service)
    _seances =
        seancesFactices.map((s) => Map<String, dynamic>.from(s)).toList();
  }

  String _deux(int n) => n.toString().padLeft(2, '0');

  String _heure(String iso) {
    final d = DateTime.parse(iso).toLocal();
    return '${_deux(d.hour)}:${_deux(d.minute)}';
  }

  String _jour(String iso) {
    final d = DateTime.parse(iso).toLocal();
    return '${_deux(d.day)}/${_deux(d.month)}';
  }

  void _ouvrir(Map<String, dynamic> s) {
    // TODO: POST /seances/{id}/ouvrir
    setState(() => s['ouverte_a'] = DateTime.now().toUtc().toIso8601String());
  }

  void _afficherQr(Map<String, dynamic> s) {
    // TODO: ouvrir seance_qr_screen (nécessite qr_flutter)
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Écran du QR : à venir')),
    );
  }

  Future<void> _fermer(Map<String, dynamic> s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Fermer la séance ?'),
        content: const Text(
            'Une séance fermée ne peut pas être rouverte. Les étudiants ne pourront plus pointer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
    if (ok == true) {
      // TODO: POST /seances/{id}/fermer
      setState(
          () => s['fermee_a'] = DateTime.now().toUtc().toIso8601String());
    }
  }

  Widget _statut(Map<String, dynamic> s) {
    late final String texte;
    late final Color couleur;
    if (s['fermee_a'] != null) {
      texte = 'Terminée';
      couleur = Colors.grey;
    } else if (s['ouverte_a'] != null) {
      texte = 'En cours';
      couleur = Colors.green;
    } else {
      texte = 'À venir';
      couleur = Colors.orange;
    }
    return Chip(
      label: Text(texte, style: TextStyle(color: couleur)),
      backgroundColor: couleur.withValues(alpha: 0.12),
      side: BorderSide(color: couleur),
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _boutons(Map<String, dynamic> s) {
    if (s['fermee_a'] != null) {
      return const SizedBox.shrink();
    }
    if (s['ouverte_a'] == null) {
      return FilledButton.icon(
        onPressed: () => _ouvrir(s),
        icon: const Icon(Icons.lock_open),
        label: const Text('Ouvrir'),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton.icon(
          onPressed: () => _afficherQr(s),
          icon: const Icon(Icons.qr_code),
          label: const Text('Afficher le QR'),
        ),
        OutlinedButton.icon(
          onPressed: () => _fermer(s),
          icon: const Icon(Icons.lock),
          label: const Text('Fermer'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes séances')),
      body: _seances.isEmpty
          ? const Center(child: Text('Aucune séance en cours ou à venir'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _seances.length,
              itemBuilder: (context, i) {
                final s = _seances[i];
                final cours = s['cours'] as Map<String, dynamic>;
                final termine = s['fermee_a'] != null;
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${cours['code']} – ${cours['intitule']}',
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _statut(s),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_jour(s['debut'])}  ${_heure(s['debut'])} - ${_heure(s['fin'])}',
                          style: const TextStyle(color: Colors.grey),
                        ),
                        if (!termine) const SizedBox(height: 12),
                        _boutons(s),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}