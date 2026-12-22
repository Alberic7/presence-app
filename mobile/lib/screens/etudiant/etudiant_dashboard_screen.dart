import 'package:material_ui/material_ui.dart';
import '../../core/exceptions.dart';
import '../../core/formats.dart';
import '../../services/etudiant_service.dart';
import '../../widgets/erreur_chargement.dart';
import '../../widgets/etudiant_nav_bar.dart';

class EtudiantDashboardScreen extends StatefulWidget {
  const EtudiantDashboardScreen({super.key});

  @override
  State<EtudiantDashboardScreen> createState() => _EtudiantDashboardScreenState();
}

class _EtudiantDashboardScreenState extends State<EtudiantDashboardScreen> {
  final EtudiantService _etudiantService = EtudiantService();

  Map<String, dynamic> _indicateurs = {};
  List<dynamic> _parCours = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await _etudiantService.getDashboard();

      if (!mounted) return;

      setState(() {
        _indicateurs = response['indicateurs'] as Map<String, dynamic>;
        _parCours = response['par_cours'] as List;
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

  Widget _statCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// null tant qu'aucune séance n'est terminée.
  num? get _tauxPresence => _indicateurs['taux_presence'] as num?;

  @override
  Widget build(BuildContext context) {
    const violet = Color(0xFF5B4BDB);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FC),
      appBar: AppBar(
        title: const Text('Mon tableau de bord'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _loadDashboard,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? ErreurChargement(
                  message: _error!,
                  onReessayer: _loadDashboard,
                )
              : RefreshIndicator(
                  onRefresh: _loadDashboard,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const Text(
                        'Vue d’ensemble',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          _statCard(
                            'Cours suivis',
                            '${_indicateurs['cours_suivis'] ?? 0}',
                            Icons.menu_book_outlined,
                            violet,
                          ),
                          const SizedBox(width: 12),
                          _statCard(
                            'Séances terminées',
                            '${_indicateurs['seances_terminees'] ?? 0}',
                            Icons.event_available_outlined,
                            Colors.blue,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _statCard(
                            'Présences',
                            '${_indicateurs['presences'] ?? 0}',
                            Icons.check_circle_outline,
                            Colors.green,
                          ),
                          const SizedBox(width: 12),
                          _statCard(
                            'Absences',
                            '${_indicateurs['absences'] ?? 0}',
                            Icons.event_busy_outlined,
                            Colors.red,
                          ),
                        ],
                      ),
                      const SizedBox(height: 25),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Taux de présence',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Center(
                              child: SizedBox(
                                height: 150,
                                width: 150,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    CircularProgressIndicator(
                                      value: ((_tauxPresence ?? 0) / 100)
                                          .clamp(0.0, 1.0),
                                      strokeWidth: 12,
                                      backgroundColor: const Color(0xFFECE9FF),
                                      color: violet,
                                      strokeCap: StrokeCap.round,
                                    ),
                                    Center(
                                      child: Text(
                                        formatTaux(_tauxPresence),
                                        style: const TextStyle(
                                          fontSize: 25,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 15),
                            const Text(
                              'Ce pourcentage représente ta régularité aux séances.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 25),
                      const Text(
                        'Statistiques par cours',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_parCours.isEmpty)
                        const Card(
                          color: Colors.white,
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Text(
                              'Aucune statistique par cours disponible.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        )
                      else
                        ..._parCours.map((cours) {
                          final presences = cours['presences'] as int;
                          final absences =
                              (cours['attendues'] as int) - presences;

                          return Card(
                            color: Colors.white,
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: Color(0xFFECE9FF),
                                child: Icon(
                                  Icons.menu_book,
                                  color: violet,
                                ),
                              ),
                              title: Text(
                                '${cours['code']} – ${cours['intitule']}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                'Présences : $presences • Absences : $absences',
                              ),
                              trailing: Text(
                                formatTaux(cours['taux'] as num?),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
      bottomNavigationBar: const EtudiantNavBar(index: 3),
    );
  }
}
