import 'package:material_ui/material_ui.dart';
import '../core/session.dart';
import '../services/auth_service.dart';

/// Accueil des enseignants et de l'administrateur en attendant les écrans de
/// Saandiyath. À supprimer quand router.dart utilisera EnseignantHomeScreen et
/// AdminHomeScreen.
class AccueilProvisoireScreen extends StatelessWidget {
  final String titre;

  const AccueilProvisoireScreen({super.key, required this.titre});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(titre),
        actions: [
          IconButton(
            onPressed: () => AuthService().logout(),
            tooltip: 'Se déconnecter',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Bonjour ${session.utilisateur?.name ?? ''}.\n'
            'Cet espace arrive bientôt.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
