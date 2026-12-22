import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../core/exceptions.dart';
import '../../models/seance.dart';
import '../../services/etudiant_service.dart';
import '../../widgets/erreur_chargement.dart';
import '../../widgets/etudiant_nav_bar.dart';

/// Choix de la séance ouverte, puis scan du QR affiché par l'enseignant.
class ScanQrScreen extends StatefulWidget {
  /// Séance choisie sur l'accueil, ou null en venant de la barre du bas.
  final int? seanceId;

  const ScanQrScreen({super.key, this.seanceId});

  @override
  State<ScanQrScreen> createState() => _ScanQrScreenState();
}

class _ScanQrScreenState extends State<ScanQrScreen> {
  final EtudiantService _etudiantService = EtudiantService();

  List<Seance> _seances = [];
  int? _seanceId;
  bool _isLoading = true;
  bool _hasScanned = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSeances();
  }

  Future<void> _loadSeances() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final seances = await _etudiantService.getSeances();
      if (!mounted) return;
      setState(() {
        _seances = seances.where((s) => s.estOuverte).toList();
        _seanceId = _choisir(_seanceId ?? widget.seanceId);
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

  /// Garde [id] si la séance est ouverte, ou prend la seule séance ouverte.
  int? _choisir(int? id) {
    if (_seances.any((s) => s.id == id)) return id;
    return _seances.length == 1 ? _seances.first.id : null;
  }

  void _onDetect(BarcodeCapture capture) {
    final qr = capture.barcodes.firstOrNull?.rawValue;
    if (_hasScanned || _seanceId == null || qr == null || qr.isEmpty) return;

    // La caméra lit le même QR plusieurs fois par seconde.
    _hasScanned = true;
    context.go('/etudiant/pointage', extra: (seanceId: _seanceId!, qr: qr));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FC),
      appBar: AppBar(
        title: const Text('Pointer ma présence'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _loadSeances,
            tooltip: 'Actualiser',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? ErreurChargement(message: _error!, onReessayer: _loadSeances)
              : _seances.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Aucune séance ouverte. Attends que ton enseignant '
                          'ouvre la séance, puis actualise.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : _scanner(),
      bottomNavigationBar: const EtudiantNavBar(index: 1),
    );
  }

  Widget _scanner() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Sélectionne ta séance',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          initialValue: _seanceId,
          isExpanded: true,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
          hint: const Text('Choisir une séance'),
          items: [
            for (final seance in _seances)
              DropdownMenuItem(value: seance.id, child: Text(seance.titre)),
          ],
          onChanged: (id) => setState(() => _seanceId = id),
        ),
        const SizedBox(height: 25),
        if (_seanceId != null)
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
                      onDetect: _onDetect,
                      errorBuilder: (context, error) => _erreurCamera(error),
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 18),
        const Text(
          'Ta position puis ton empreinte, ton visage ou le code du téléphone '
          'seront demandés avant l’envoi.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey, fontSize: 13),
        ),
      ],
    );
  }

  Widget _erreurCamera(MobileScannerException erreur) {
    final refusee =
        erreur.errorCode == MobileScannerErrorCode.permissionDenied;

    return ColoredBox(
      color: const Color(0xFFECE9FF),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            refusee
                ? 'L’accès à la caméra est refusé. Autorise-le dans les '
                    'paramètres du téléphone.'
                : 'La caméra ne démarre pas. Ferme cette page et réessaie.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
