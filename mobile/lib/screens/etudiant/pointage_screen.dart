import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../core/exceptions.dart';
import '../../core/formats.dart';
import '../../services/pointage_service.dart';

/// Après le scan : position, vérification locale, envoi, puis résultat.
class PointageScreen extends StatefulWidget {
  final int seanceId;

  /// Texte lu dans le QR, sans modification.
  final String qr;

  final PointageService? service;

  const PointageScreen({
    super.key,
    required this.seanceId,
    required this.qr,
    this.service,
  });

  @override
  State<PointageScreen> createState() => _PointageScreenState();
}

class _PointageScreenState extends State<PointageScreen> {
  late final PointageService _service = widget.service ?? PointageService();

  EtapePointage _etape = EtapePointage.position;
  DateTime? _pointeeA;
  Object? _erreur;

  @override
  void initState() {
    super.initState();
    _pointer();
  }

  Future<void> _pointer() async {
    setState(() => _erreur = null);

    try {
      final heure = await _service.pointer(
        seanceId: widget.seanceId,
        qr: widget.qr,
        onEtape: (etape) {
          if (mounted) setState(() => _etape = etape);
        },
      );
      if (mounted) setState(() => _pointeeA = heure);
    } catch (e) {
      if (mounted) setState(() => _erreur = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FC),
      appBar: AppBar(
        title: const Text('Pointer ma présence'),
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: _pointeeA != null
                ? _succes(_pointeeA!)
                : _erreur != null
                    ? _echec(_erreur!)
                    : _enCours(),
          ),
        ),
      ),
    );
  }

  List<Widget> _enCours() => [
        const CircularProgressIndicator(),
        const SizedBox(height: 20),
        Text(
          switch (_etape) {
            EtapePointage.position => 'Recherche de ta position...',
            EtapePointage.identite => 'Confirme ton identité...',
            EtapePointage.envoi => 'Envoi du pointage...',
          },
          style: const TextStyle(fontSize: 16),
        ),
      ];

  List<Widget> _succes(DateTime heure) => [
        const Icon(Icons.check_circle, size: 80, color: Colors.green),
        const SizedBox(height: 20),
        Text(
          'Présence enregistrée à ${formatHeure(heure)}.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 25),
        _boutonAccueil(),
      ];

  /// Un 422 se corrige en scannant ou en se localisant de nouveau. Un 403 ou un
  /// 409 ne change pas en réessayant.
  List<Widget> _echec(Object erreur) {
    final statut = erreur is ApiException ? erreur.statusCode : null;
    final definitif = statut == 403 || statut == 409;

    return [
      const Icon(Icons.error_outline, size: 80, color: Colors.red),
      const SizedBox(height: 20),
      Text(
        messageErreur(erreur),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 16),
      ),
      if (statut == 403) ...[
        const SizedBox(height: 10),
        const Text(
          'Vois l’administrateur pour ton inscription ou ton téléphone.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
      ],
      const SizedBox(height: 25),
      if (!definitif) ...[
        FilledButton(
          onPressed: () => context.go('/etudiant/scan?seance=${widget.seanceId}'),
          child: const Text('Scanner de nouveau'),
        ),
        if (statut != 422)
          TextButton(onPressed: _pointer, child: const Text('Réessayer')),
      ],
      _boutonAccueil(),
    ];
  }

  Widget _boutonAccueil() => TextButton(
        onPressed: () => context.go('/etudiant/accueil'),
        child: const Text('Retour à l’accueil'),
      );
}
