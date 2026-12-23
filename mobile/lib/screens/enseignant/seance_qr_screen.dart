import 'dart:async';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../core/exceptions.dart';
import '../../services/seance_service.dart';

/// Code QR à montrer à la classe. Il est redemandé au serveur à chaque
/// expiration, et l'écran reste allumé.
class SeanceQrScreen extends StatefulWidget {
  final int seanceId;
  final String? titre;

  const SeanceQrScreen({super.key, required this.seanceId, this.titre});

  @override
  State<SeanceQrScreen> createState() => _SeanceQrScreenState();
}

class _SeanceQrScreenState extends State<SeanceQrScreen> {
  static const _attenteApresErreur = Duration(seconds: 5);

  final _service = SeanceService();
  late final Timer _minuteur;
  String? _contenu;
  String? _erreur;

  /// La séance est finie : inutile de redemander un QR.
  bool _arrete = false;
  bool _chargement = false;

  /// Moment où redemander un QR. Une heure plutôt qu'un compte à rebours : elle
  /// reste juste si le téléphone met l'application en pause.
  DateTime _echeance = DateTime.now();

  @override
  void initState() {
    super.initState();
    _ecranAllume(true);
    _charger();
    _minuteur = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_arrete) return;
      if (DateTime.now().isBefore(_echeance)) {
        setState(() {}); // compte à rebours
      } else {
        _charger();
      }
    });
  }

  @override
  void dispose() {
    _minuteur.cancel();
    _ecranAllume(false);
    super.dispose();
  }

  /// Sans gravité si le téléphone refuse : le QR s'affiche quand même.
  Future<void> _ecranAllume(bool allume) async {
    try {
      await WakelockPlus.toggle(enable: allume);
    } catch (_) {}
  }

  Future<void> _charger() async {
    if (_chargement) return;
    _chargement = true;

    try {
      final qr = await _service.getQr(widget.seanceId);
      if (!mounted) return;
      setState(() {
        _contenu = qr.contenu;
        _erreur = null;
        _echeance = DateTime.now().add(Duration(seconds: qr.expireDans));
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _contenu = null; // un ancien QR serait refusé
        _erreur = messageErreur(e);
        _arrete = e is ApiException && e.statusCode < 429;
        _echeance = DateTime.now().add(_attenteApresErreur);
      });
    } finally {
      _chargement = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final reste = _echeance.difference(DateTime.now()).inSeconds;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.titre ?? 'Code QR de la séance'),
        backgroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(child: Center(child: _centre())),
              const SizedBox(height: 16),
              if (_contenu != null) ...[
                Text(
                  'Nouveau code dans ${reste < 0 ? 0 : reste} s',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Les étudiants le scannent depuis leur application.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
              ],
              OutlinedButton.icon(
                onPressed: () => context
                    .push('/enseignant/seances/${widget.seanceId}/presences'),
                icon: const Icon(Icons.people_outline),
                label: const Text('Voir les présences en direct'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _centre() {
    if (_erreur != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _arrete ? Icons.event_busy : Icons.cloud_off,
            size: 50,
            color: Colors.grey,
          ),
          const SizedBox(height: 12),
          Text(_erreur!, textAlign: TextAlign.center),
          if (!_arrete) ...[
            const SizedBox(height: 8),
            const Text(
              'Nouvel essai dans quelques secondes…',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ],
      );
    }
    if (_contenu == null) return const CircularProgressIndicator();

    return QrImageView(
      data: _contenu!,
      backgroundColor: Colors.white,
      semanticsLabel: 'Code QR de la séance',
    );
  }
}
