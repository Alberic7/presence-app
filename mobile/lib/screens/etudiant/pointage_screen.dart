
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../services/etudiant/pointage_service.dart';
import '../../services/student_service.dart';

class PointageScreen extends StatefulWidget {
  const PointageScreen({super.key});

  @override
  State<PointageScreen> createState() => _PointageScreenState();
}

class _PointageScreenState extends State<PointageScreen> {
  final MobileScannerController _scannerController =
      MobileScannerController();
  final PointageService _pointageService = PointageService();
  final StudentService _studentService = StudentService();

  List<dynamic> _seances = [];
  dynamic _selectedSeanceId;
  bool _isLoading = true;
  bool _isProcessing = false;
  bool _hasScanned = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSeances();
  }

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _loadSeances() async {
    try {
      final seances = await _studentService.getSeances();
      if (!mounted) return;
      setState(() {
        _seances = seances;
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

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_hasScanned || _isProcessing || _selectedSeanceId == null) return;

    final barcode = capture.barcodes.firstOrNull;
    final qr = barcode?.rawValue;

    if (qr == null || qr.trim().isEmpty) return;

    setState(() {
      _hasScanned = true;
      _isProcessing = true;
    });

    await _scannerController.stop();

    try {
      await _pointageService.pointer(
        seanceId: _selectedSeanceId,
        qr: qr,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Présence enregistrée avec succès !'),
          backgroundColor: Colors.green,
        ),
      );

      context.go('/etudiant/accueil');
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _hasScanned = false;
        _isProcessing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );

      await _scannerController.start();
    }
  }

  String _seanceTitle(dynamic seance) {
    if (seance is Map<String, dynamic>) {
      final cours = seance['cours'];
      if (cours is Map<String, dynamic>) {
        return cours['nom']?.toString() ??
            cours['titre']?.toString() ??
            'Séance ${seance['id']}';
      }
      return seance['nom']?.toString() ??
          seance['titre']?.toString() ??
          'Séance ${seance['id']}';
    }
    return 'Séance';
  }

  @override
  Widget build(BuildContext context) {
    const violet = Color(0xFF5B4BDB);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FC),
      appBar: AppBar(
        title: const Text('Pointer ma présence'),
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/etudiant/accueil'),
        ),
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
                          onPressed: _loadSeances,
                          child: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  ),
                )
              : _isProcessing
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 20),
                          Text(
                            'Validation de ta présence...',
                            style: TextStyle(fontSize: 16),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Vérification GPS et identité en cours.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : _seances.isEmpty
                      ? const Center(
                          child: Text('Aucune séance disponible.'),
                        )
                      : ListView(
                          padding: const EdgeInsets.all(20),
                          children: [
                            const Text(
                              'Sélectionne ta séance',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<dynamic>(
                              initialValue: _selectedSeanceId,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              hint: const Text('Choisir une séance'),
                              items: _seances.map((seance) {
                                final id = seance['id'];
                                return DropdownMenuItem<dynamic>(
                                  value: id,
                                  child: Text(_seanceTitle(seance)),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() => _selectedSeanceId = value);
                              },
                            ),
                            const SizedBox(height: 25),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Column(
                                children: [
                                  const Text(
                                    'Scanne le QR code affiché par ton enseignant.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 15),
                                  ),
                                  const SizedBox(height: 18),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(15),
                                    child: AspectRatio(
                                      aspectRatio: 1,
                                      child: MobileScanner(
                                        controller: _scannerController,
                                        onDetect: _onDetect,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 15),
                                  const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.qr_code_scanner,
                                        color: violet,
                                      ),
                                      SizedBox(width: 8),
                                      Text('Caméra prête à scanner'),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              'La localisation et la vérification de ton identité seront demandées avant l’envoi du pointage.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        selectedItemColor: violet,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == 0) context.go('/etudiant/accueil');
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
}
