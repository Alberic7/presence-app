import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Entrée de menu qui ouvre la page [route] par-dessus l'accueil.
class MenuTile extends StatelessWidget {
  final IconData icone;
  final String titre;
  final String details;
  final String route;

  const MenuTile({
    super.key,
    required this.icone,
    required this.titre,
    required this.details,
    required this.route,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFECE9FF),
          child: Icon(icone, color: const Color(0xFF5B4BDB)),
        ),
        title: Text(titre, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(details),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(route),
      ),
    );
  }
}
