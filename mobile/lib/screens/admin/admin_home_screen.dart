import 'package:material_ui/material_ui.dart';
import '../../core/session.dart';
import '../../services/auth_service.dart';
import '../../widgets/menu_tile.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FC),
      appBar: AppBar(
        title: const Text('Administration'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => AuthService().logout(),
            tooltip: 'Se déconnecter',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Bonjour ${session.utilisateur?.name ?? ''}',
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          const MenuTile(
            icone: Icons.bar_chart,
            titre: 'Tableau de bord',
            details: 'Indicateurs et graphiques',
            route: '/admin/dashboard',
          ),
          const MenuTile(
            icone: Icons.menu_book,
            titre: 'Cours',
            details: 'Ajouter, modifier, supprimer',
            route: '/admin/cours',
          ),
          const MenuTile(
            icone: Icons.people,
            titre: 'Étudiants',
            details: 'Comptes, inscriptions, téléphones',
            route: '/admin/etudiants',
          ),
          const MenuTile(
            icone: Icons.meeting_room,
            titre: 'Salles',
            details: 'Ajouter, modifier, supprimer',
            route: '/admin/salles',
          ),
          const MenuTile(
            icone: Icons.upload_file,
            titre: 'Import de l\'emploi du temps',
            details: 'Fichier CSV ou Excel',
            route: '/admin/import',
          ),
          const MenuTile(
            icone: Icons.file_download_outlined,
            titre: 'Séances terminées',
            details: 'Présences et export PDF ou CSV',
            route: '/admin/export',
          ),
        ],
      ),
    );
  }
}
