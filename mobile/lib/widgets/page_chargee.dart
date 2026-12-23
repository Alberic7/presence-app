import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../core/exceptions.dart';
import 'erreur_chargement.dart';

/// Page qui charge ses données : attente, erreur avec « Réessayer », puis
/// contenu que l'on peut tirer vers le bas pour actualiser.
class PageChargee<T> extends StatefulWidget {
  final String titre;
  final Future<T> Function() charger;

  /// `recharger` relit les données sans vider la page.
  final Widget Function(T donnees, Future<void> Function() recharger) corps;
  final Widget Function(T donnees, Future<void> Function() recharger)? bouton;
  final List<Widget> actions;

  /// Actualise aussi la page toute seule à cet intervalle.
  final Duration? intervalle;

  const PageChargee({
    super.key,
    required this.titre,
    required this.charger,
    required this.corps,
    this.bouton,
    this.actions = const [],
    this.intervalle,
  });

  @override
  State<PageChargee<T>> createState() => _PageChargeeState<T>();
}

class _PageChargeeState<T> extends State<PageChargee<T>> {
  T? _donnees;
  String? _erreur;
  Timer? _minuteur;

  @override
  void initState() {
    super.initState();
    _charger();
    if (widget.intervalle case final intervalle?) {
      _minuteur = Timer.periodic(intervalle, (_) => _charger(discret: true));
    }
  }

  @override
  void dispose() {
    _minuteur?.cancel();
    super.dispose();
  }

  /// [discret] : actualisation automatique, sans message si elle échoue.
  Future<void> _charger({bool discret = false}) async {
    try {
      final donnees = await widget.charger();
      if (!mounted) return;
      setState(() {
        _donnees = donnees;
        _erreur = null;
      });
    } catch (e) {
      if (!mounted) return;
      if (_donnees == null) {
        setState(() => _erreur = messageErreur(e));
      } else if (!discret) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(messageErreur(e))));
      }
    }
  }

  void _reessayer() {
    setState(() => _erreur = null);
    _charger();
  }

  @override
  Widget build(BuildContext context) {
    final donnees = _donnees;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FC),
      appBar: AppBar(
        title: Text(widget.titre),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _charger,
            tooltip: 'Actualiser',
            icon: const Icon(Icons.refresh),
          ),
          ...widget.actions,
        ],
      ),
      floatingActionButton:
          donnees == null ? null : widget.bouton?.call(donnees, _charger),
      body: donnees != null
          ? RefreshIndicator(
              onRefresh: _charger,
              child: widget.corps(donnees, _charger),
            )
          : _erreur != null
              ? ErreurChargement(message: _erreur!, onReessayer: _reessayer)
              : const Center(child: CircularProgressIndicator()),
    );
  }
}

/// Liste vide, que l'on peut quand même tirer pour actualiser.
class ListeVide extends StatelessWidget {
  final String message;

  const ListeVide(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(40),
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.grey),
        ),
      ],
    );
  }
}
