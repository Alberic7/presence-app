import 'package:material_ui/material_ui.dart';
import '../../core/exceptions.dart';
import '../../core/formats.dart';
import '../../models/presence.dart';
import '../../services/etudiant_service.dart';
import '../../widgets/erreur_chargement.dart';
import '../../widgets/etudiant_nav_bar.dart';

class HistoriqueScreen extends StatefulWidget {
  const HistoriqueScreen({super.key});

  @override
  State<HistoriqueScreen> createState() => _HistoriqueScreenState();
}

class _HistoriqueScreenState extends State<HistoriqueScreen> {
  final EtudiantService _etudiantService = EtudiantService();

  List<Presence> _presences = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPresences();
  }

  Future<void> _loadPresences() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final presences = await _etudiantService.getPresences();

      if (!mounted) return;

      setState(() {
        _presences = presences;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = messageErreur(e);
        _isLoading = false;
      });
    }
  }

  // Le serveur ne renvoie que les présences acceptées. Les absences par cours
  // sont dans le tableau de bord.
  Widget _presenceCard(Presence presence) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFE2F6EA),
          child: Icon(Icons.check_circle, color: Colors.green),
        ),
        title: Text(
          presence.cours,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            'Séance du ${formatDate(presence.debut)} à '
            '${formatHeure(presence.debut)}\n'
            'Pointée à ${formatHeure(presence.pointeeA)}',
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FC),
      appBar: AppBar(
        title: const Text('Mon historique'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _loadPresences,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? ErreurChargement(
                  message: _error!,
                  onReessayer: _loadPresences,
                )
              : _presences.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.history,
                            size: 65,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 15),
                          Text(
                            'Aucune présence enregistrée.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadPresences,
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          Text(
                            '${_presences.length} enregistrement(s)',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 15),
                          ..._presences.map(_presenceCard),
                        ],
                      ),
                    ),
      bottomNavigationBar: const EtudiantNavBar(index: 2),
    );
  }
}
