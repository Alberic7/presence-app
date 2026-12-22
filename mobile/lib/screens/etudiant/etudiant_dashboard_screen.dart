
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../services/etudiant_service.dart';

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

      final data = response['data'] ?? response;

      setState(() {
        _indicateurs = Map<String, dynamic>.from(
          data['indicateurs'] ?? {},
        );

        final cours = data['par_cours'] ?? [];
        _parCours = cours is List ? cours : [];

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

  double get _attendanceRate {
    final value = _indicateurs['taux_presence'];
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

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
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 15),
                        ElevatedButton(
                          onPressed: _loadDashboard,
                          child: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  ),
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
                                      value: (_attendanceRate / 100)
                                          .clamp(0.0, 1.0),
                                      strokeWidth: 12,
                                      backgroundColor: const Color(0xFFECE9FF),
                                      color: violet,
                                      strokeCap: StrokeCap.round,
                                    ),
                                    Center(
                                      child: Text(
                                        '${_attendanceRate.toStringAsFixed(1)}%',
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
                          final nom = cours['cours']?['nom'] ??
                              cours['nom'] ??
                              cours['titre'] ??
                              'Cours';

                          final presences = cours['presences'] ?? 0;
                          final absences = cours['absences'] ?? 0;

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
                                nom.toString(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                'Présences : $presences • Absences : $absences',
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 3,
        selectedItemColor: violet,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == 0) context.go('/etudiant/accueil');
          if (index == 1) context.go('/etudiant/pointage');
          if (index == 2) context.go('/etudiant/historique');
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
