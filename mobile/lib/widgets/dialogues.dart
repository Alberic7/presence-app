import 'package:material_ui/material_ui.dart';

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