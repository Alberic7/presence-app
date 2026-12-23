import 'package:material_ui/material_ui.dart';
import '../core/exceptions.dart';

Future<bool> confirmer(
    BuildContext context, String titre, String message) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titre),
      content: Text(message),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmer')),
      ],
    ),
  );
  return ok ?? false;
}

/// Lance [action] et affiche [succes], ou l'erreur. Retourne true si l'action
/// a réussi.
Future<bool> executer(
  BuildContext context,
  Future<void> Function() action, {
  String? succes,
}) async {
  final messages = ScaffoldMessenger.of(context);
  try {
    await action();
    if (succes != null) messages.showSnackBar(SnackBar(content: Text(succes)));
    return true;
  } catch (e) {
    messages.showSnackBar(SnackBar(content: Text(messageErreur(e))));
    return false;
  }
}
