import 'package:material_ui/material_ui.dart';
import 'admin_dashboard_screen.dart';
import 'cours_screen.dart';
import 'etudiants_screen.dart';
import 'salles_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  Widget _entree(BuildContext context, IconData icone, String titre,
      String details, Widget? ecran) {
    return Card(
      child: ListTile(
        leading: Icon(icone, size: 30),
        title: Text(titre),
        subtitle: Text(details),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          if (ecran == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('À venir')),
            );
            return;
          }
          Navigator.push(
              context, MaterialPageRoute(builder: (_) => ecran));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Administration')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _entree(context, Icons.dashboard, 'Tableau de bord',
              'Indicateurs et graphiques', const AdminDashboardScreen()),
          _entree(context, Icons.menu_book, 'Cours',
              'Ajouter, modifier, supprimer', const CoursScreen()),
          _entree(context, Icons.people, 'Étudiants',
              'Comptes, inscriptions, téléphones', const EtudiantsScreen()),
          _entree(context, Icons.meeting_room, 'Salles',
              'Gérer les salles', const SallesScreen()),
          // TODO: remplacer null par ImportScreen (nécessite file_picker)
          _entree(context, Icons.upload_file, 'Import emploi du temps',
              'Fichier CSV ou Excel', null),
        ],
      ),
    );
  }
}