import 'package:material_ui/material_ui.dart';
import '../core/exceptions.dart';

/// Formulaire dans un dialogue. Il ne se ferme qu'une fois enregistré : si le
/// serveur refuse, l'erreur s'affiche et la saisie est conservée.
class DialogueFormulaire extends StatefulWidget {
  final String titre;

  /// `rafraichir` redessine les champs après un choix.
  final List<Widget> Function(VoidCallback rafraichir) champs;
  final Future<void> Function() onEnregistrer;

  /// Message par champ refusé par le serveur (422), par exemple une adresse déjà prise.
  final Map<String, String> refus;

  const DialogueFormulaire({
    super.key,
    required this.titre,
    required this.champs,
    required this.onEnregistrer,
    this.refus = const {},
  });

  /// Retourne true si le formulaire a été enregistré.
  Future<bool> ouvrir(BuildContext context) async =>
      await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => this,
      ) ??
      false;

  @override
  State<DialogueFormulaire> createState() => _DialogueFormulaireState();
}

class _DialogueFormulaireState extends State<DialogueFormulaire> {
  final _cle = GlobalKey<FormState>();
  bool _envoi = false;
  String? _erreur;

  Future<void> _enregistrer() async {
    if (!_cle.currentState!.validate()) return;
    setState(() {
      _envoi = true;
      _erreur = null;
    });

    try {
      await widget.onEnregistrer();
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _envoi = false;
        _erreur = _message(e);
      });
    }
  }

  String _message(Object e) {
    final details = e is ApiException ? e.data['errors'] : null;
    if (details is Map) {
      for (final MapEntry(:key, :value) in widget.refus.entries) {
        if (details.containsKey(key)) return value;
      }
    }
    return messageErreur(e);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.titre),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: _cle,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...widget.champs(() => setState(() {})),
                if (_erreur != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      _erreur!,
                      style:
                          TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _envoi ? null : () => Navigator.pop(context, false),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: _envoi ? null : _enregistrer,
          child: Text(_envoi ? 'Envoi…' : 'Enregistrer'),
        ),
      ],
    );
  }
}

/// Validateur des champs obligatoires.
String? obligatoire(Object? valeur) =>
    valeur == null || (valeur is String && valeur.trim().isEmpty)
        ? 'Obligatoire'
        : null;
