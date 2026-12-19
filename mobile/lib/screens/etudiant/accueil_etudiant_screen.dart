
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/api_constants.dart';
import '../../services/etudiant/student_service.dart';

class AccueilEtudiantScreen extends StatefulWidget {
  const AccueilEtudiantScreen({super.key});

  @override
  State<AccueilEtudiantScreen> createState() =>
      _AccueilEtudiantScreenState();
}

class _AccueilEtudiantScreenState extends State<AccueilEtudiantScreen> {
  late final StudentService _studentService;

  Map<String, dynamic> _profile = {};
  Map<String, dynamic> _indicateurs = {};

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _studentService = StudentService(
      apiClient: ApiClient(
        baseUrl: ApiConstants.baseUrl,
      ),
    );
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _studentService.getProfile(),
        _studentService.getDashboard(),
      ]);

      final profileResponse = results[0];
      final dashboardResponse = results[1];

      final user = profileResponse['user'];

      final profile = user is Map
          ? Map<String, dynamic>.from(user)
          : profileResponse;

      final indicators = dashboardResponse['indicateurs'];

      if (!mounted) return;

      setState(() {
        _profile = profile;
        _indicateurs = indicators is Map
            ? Map<String, dynamic>.from(indicators)
            : {};
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString();
        _isLoading = false;
      });
    }
  }

  String get _firstName {
    final prenom = _profile['prenom']?.toString();
    final name = _profile['name']?.toString();
    final nom = _profile['nom']?.toString();

    if (prenom != null && prenom.isNotEmpty) return prenom;
    if (name != null && name.isNotEmpty) return name;
    if (nom != null && nom.isNotEmpty) return nom;

    return 'Étudiant';
  }

  String _formatValue(dynamic value) {
    if (value == null) return '–';
    return value.toString();
  }

  String _formatRate(dynamic value) {
    if (value == null) return '–';
    return '${value.toString()} %';
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFECEAF2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 18),
          Text(
            value,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Color(0xFF242035),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    final taux = _indicateurs['taux_presence'];

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Bonjour,',
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _firstName,
                      style: const TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF242035),
                      ),
                    ),
                  ],
                ),
              ),
              CircleAvatar(
                radius: 25,
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.primary.withValues(
                    alpha: 0.75,
                  ),
                ],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ton assiduité',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _formatRate(taux),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Continue à être régulier dans tes cours !',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Vue d’ensemble',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Color(0xFF242035),
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 1.15,
            children: [
              _buildStatCard(
                title: 'Cours suivis',
                value: _formatValue(
                  _indicateurs['cours_suivis'],
                ),
                icon: Icons.menu_book_rounded,
                color: Colors.deepPurple,
              ),
              _buildStatCard(
                title: 'Séances terminées',
                value: _formatValue(
                  _indicateurs['seances_terminees'],
                ),
                icon: Icons.event_available_rounded,
                color: Colors.blue,
              ),
              _buildStatCard(
                title: 'Présences',
                value: _formatValue(
                  _indicateurs['presences'],
                ),
                icon: Icons.check_circle_outline,
                color: Colors.green,
              ),
              _buildStatCard(
                title: 'Absences',
                value: _formatValue(
                  _indicateurs['absences'],
                ),
                icon: Icons.cancel_outlined,
                color: Colors.redAccent,
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Reste régulier et garde le cap !',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black54,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FC),
      appBar: AppBar(
        title: const Text(
          'Mon espace étudiant',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.cloud_off_outlined,
                          size: 55,
                          color: Colors.redAccent,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Impossible de charger tes données.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: _loadData,
                          child: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  ),
                )
              : _buildDashboard(),
    );
  }
}
