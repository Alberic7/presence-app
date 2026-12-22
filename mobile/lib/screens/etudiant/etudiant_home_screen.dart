import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../core/exceptions.dart';
import '../../core/formats.dart';
import '../../core/session.dart';
import '../../models/seance.dart';
import '../../services/auth_service.dart';
import '../../services/etudiant_service.dart';
import '../../widgets/erreur_chargement.dart';
import '../../widgets/etudiant_nav_bar.dart';

class EtudiantHomeScreen extends StatefulWidget {
  const EtudiantHomeScreen({super.key});

  @override
  State<EtudiantHomeScreen> createState() =>
      _EtudiantHomeScreenState();
}

class _EtudiantHomeScreenState extends State<EtudiantHomeScreen> {
  final EtudiantService _etudiantService = EtudiantService();
  final AuthService _authService = AuthService();

  List<Seance> _seances = [];
  Map<String, dynamic> _indicateurs = {};
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final seances = await _etudiantService.getSeances();
      final dashboard = await _etudiantService.getDashboard();

      if (!mounted) return;

      setState(() {
        _seances = seances;
        _indicateurs = dashboard['indicateurs'] as Map<String, dynamic>;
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

  Widget _statCard(String label, dynamic value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF5B4BDB), size: 27),
            const SizedBox(height: 10),
            Text(
              value?.toString() ?? '0',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FC),
      appBar: AppBar(
        title: const Text('Mon espace étudiant'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _loadData,
            tooltip: 'Actualiser',
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: _authService.logout,
            tooltip: 'Se déconnecter',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? ErreurChargement(
                  message: _error!,
                  onReessayer: _loadData,
                )
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF5B4BDB), Color(0xFF8878F2)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Bienvenue,',
                              style: TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              session.utilisateur?.name ?? '',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Prêt à suivre tes cours ?',
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 25),
                      const Text(
                        'Mes séances',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      if (_seances.isEmpty)
                        const Text(
                          'Aucune séance en cours ou à venir.',
                          style: TextStyle(color: Colors.grey),
                        )
                      else
                        ..._seances.map(_seanceTile),
                      const SizedBox(height: 25),
                      const Text(
                        'Mon activité',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          _statCard(
                            'Cours suivis',
                            _indicateurs['cours_suivis'],
                            Icons.menu_book_outlined,
                          ),
                          const SizedBox(width: 12),
                          _statCard(
                            'Présences',
                            _indicateurs['presences'],
                            Icons.check_circle_outline,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _statCard(
                            'Absences',
                            _indicateurs['absences'],
                            Icons.event_busy_outlined,
                          ),
                          const SizedBox(width: 12),
                          _statCard(
                            'Taux de présence',
                            formatTaux(_indicateurs['taux_presence'] as num?),
                            Icons.trending_up,
                          ),
                        ],
                      ),
                      const SizedBox(height: 25),
                      const Text(
                        'Accès rapide',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      _menuTile(
                        context,
                        'Mon historique',
                        'Consulter mes présences',
                        Icons.history,
                        '/etudiant/historique',
                      ),
                      _menuTile(
                        context,
                        'Mon tableau de bord',
                        'Voir mes statistiques détaillées',
                        Icons.bar_chart,
                        '/etudiant/dashboard',
                      ),
                    ],
                  ),
                ),
      bottomNavigationBar: const EtudiantNavBar(index: 0),
    );
  }

  /// « Pointer » n'est actif que si l'enseignant a ouvert la séance.
  Widget _seanceTile(Seance seance) {
    final etat = seance.estTerminee
        ? 'Terminée'
        : seance.estOuverte
            ? 'En cours'
            : 'Pas encore ouverte';

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(
          seance.titre,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${formatDate(seance.debut)}, ${formatHeure(seance.debut)} - '
          '${formatHeure(seance.fin)}\n$etat',
        ),
        trailing: FilledButton(
          onPressed: seance.estOuverte
              ? () => context.go('/etudiant/scan?seance=${seance.id}')
              : null,
          child: const Text('Pointer'),
        ),
      ),
    );
  }

  Widget _menuTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    String route,
  ) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFECE9FF),
          child: Icon(icon, color: const Color(0xFF5B4BDB)),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.go(route),
      ),
    );
  }
}
