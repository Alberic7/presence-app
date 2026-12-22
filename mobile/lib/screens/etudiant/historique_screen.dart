
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../services/etudiant_service.dart';

class HistoriqueScreen extends StatefulWidget {
  const HistoriqueScreen({super.key});

  @override
  State<HistoriqueScreen> createState() => _HistoriqueScreenState();
}

class _HistoriqueScreenState extends State<HistoriqueScreen> {
  final EtudiantService _etudiantService = EtudiantService();

  List<dynamic> _presences = [];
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
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  String _getCours(dynamic presence) {
    if (presence is! Map) return 'Cours non renseigné';

    final seance = presence['seance'];

    if (seance is Map) {
      final cours = seance['cours'];

      if (cours is Map) {
        return cours['nom']?.toString() ??
            cours['titre']?.toString() ??
            'Cours non renseigné';
      }

      return seance['nom']?.toString() ??
          seance['titre']?.toString() ??
          'Cours non renseigné';
    }

    return presence['cours']?.toString() ?? 'Cours non renseigné';
  }

  String _getDate(dynamic presence) {
    if (presence is! Map) return 'Date inconnue';

    final date = presence['date'] ??
        presence['created_at'] ??
        presence['date_pointage'];

    if (date == null) return 'Date inconnue';

    final parsed = DateTime.tryParse(date.toString());

    if (parsed == null) return date.toString();

    return '${parsed.day.toString().padLeft(2, '0')}/'
        '${parsed.month.toString().padLeft(2, '0')}/'
        '${parsed.year}';
  }

  String _getStatus(dynamic presence) {
    if (presence is! Map) return 'Inconnu';

    return (presence['statut'] ?? presence['status'] ?? 'Présent')
        .toString();
  }

  bool _isPresent(dynamic presence) {
    final status = _getStatus(presence).toLowerCase();

    return status == 'present' ||
        status == 'présent' ||
        status == 'valide' ||
        status == 'validé';
  }

  Widget _presenceCard(dynamic presence) {
    final present = _isPresent(presence);

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          backgroundColor: present
              ? const Color(0xFFE2F6EA)
              : const Color(0xFFFFE8E8),
          child: Icon(
            present ? Icons.check_circle : Icons.cancel,
            color: present ? Colors.green : Colors.red,
          ),
        ),
        title: Text(
          _getCours(presence),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(_getDate(presence)),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: present
                ? const Color(0xFFE2F6EA)
                : const Color(0xFFFFE8E8),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            present ? 'Présent' : _getStatus(presence),
            style: TextStyle(
              color: present ? Colors.green : Colors.red,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const violet = Color(0xFF5B4BDB);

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
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.cloud_off,
                          size: 50,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 12),
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 15),
                        ElevatedButton(
                          onPressed: _loadPresences,
                          child: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  ),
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
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        selectedItemColor: violet,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == 0) context.go('/etudiant/accueil');
          if (index == 1) context.go('/etudiant/pointage');
          if (index == 3) context.go('/etudiant/dashboard');
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code_scanner),
            label: 'Pointage',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Historique',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Stats',
          ),
        ],
      ),
    );
  }
}
