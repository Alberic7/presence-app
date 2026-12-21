
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../services/student_service.dart';

class AccueilEtudiantScreen extends StatefulWidget {
  const AccueilEtudiantScreen({super.key});

  @override
  State<AccueilEtudiantScreen> createState() =>
      _AccueilEtudiantScreenState();
}

class _AccueilEtudiantScreenState extends State<AccueilEtudiantScreen> {
  final StudentService _studentService = StudentService();

  Map<String, dynamic> _profile = {};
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
      final results = await Future.wait([
        _studentService.getProfile(),
        _studentService.getDashboard(),
      ]);

      if (!mounted) return;

      final profileResponse = results[0];
      final dashboardResponse = results[1];

      setState(() {
        _profile = Map<String, dynamic>.from(
          profileResponse['user'] ?? profileResponse['data'] ?? profileResponse,
        );
        _indicateurs = Map<String, dynamic>.from(
          dashboardResponse['indicateurs'] ??
              dashboardResponse['data']?['indicateurs'] ??
              {},
        );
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

  String get _studentName {
    final prenom = _profile['prenom']?.toString() ?? '';
    final nom = _profile['nom']?.toString() ?? '';
    final name = '$prenom $nom'.trim();
    return name.isEmpty ? 'Étudiant' : name;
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
    const violet = Color(0xFF5B4BDB);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FC),
      appBar: AppBar(
        title: const Text('Mon espace étudiant'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _loadData,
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
                        const Icon(Icons.cloud_off, size: 50, color: Colors.grey),
                        const SizedBox(height: 12),
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 15),
                        ElevatedButton(
                          onPressed: _loadData,
                          child: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  ),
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
                              _studentName,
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
                            '${_indicateurs['taux_presence'] ?? 0}%',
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
                        'Pointer ma présence',
                        'Scanner le QR code du cours',
                        Icons.qr_code_scanner,
                        '/etudiant/pointage',
                      ),
                      _menuTile(
                        context,
                        'Mon historique',
                        'Consulter mes présences et absences',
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
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: violet,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == 1) context.go('/etudiant/pointage');
          if (index == 2) context.go('/etudiant/historique');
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
