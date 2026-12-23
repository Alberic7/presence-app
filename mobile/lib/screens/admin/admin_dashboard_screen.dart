import 'package:material_ui/material_ui.dart';
import '../../data/donnees_factices.dart';
import '../../models/dashboard_data.dart';
import '../../widgets/chart_widgets.dart';
import '../../widgets/stat_card.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  double? _num(dynamic v) => (v as num?)?.toDouble();

  String _pourcent(double? v) => v == null ? '–' : '${v.toStringAsFixed(0)} %';

  @override
  Widget build(BuildContext context) {
    // TODO: remplacer par GET /dashboard/admin (dashboard_service)
    final data = DashboardData.fromJson(dashboardAdminFactice);
    final parFiliere = data.graphiques['par_filiere'] ?? [];
    final parJour = data.graphiques['presences_par_jour'] ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('Tableau de bord admin')),
      body: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          StatCard(
              titre: 'Étudiants',
              valeur: data.texte('etudiants'),
              icone: Icons.people),
          StatCard(
              titre: 'Enseignants',
              valeur: data.texte('enseignants'),
              icone: Icons.school,
              couleur: Colors.teal),
          StatCard(
              titre: 'Cours',
              valeur: data.texte('cours'),
              icone: Icons.menu_book,
              couleur: Colors.deepOrange),
          StatCard(
              titre: 'Taux de présence',
              valeur: data.texte('taux_presence', suffixe: ' %'),
              icone: Icons.percent,
              couleur: Colors.green),
          StatCard(
              titre: 'Pointages refusés (7 jours)',
              valeur: data.texte('pointages_refuses'),
              icone: Icons.block,
              couleur: Colors.red),
          BarresHorizontales(
            titre: 'Présence par filière',
            max: 100,
            items: [
              for (final f in parFiliere)
                BarreItem(
                  label: f['nom'] as String,
                  valeur: _num(f['taux']),
                  texte: _pourcent(_num(f['taux'])),
                ),
            ],
          ),
          BarresHorizontales(
            titre: 'Présences par jour',
            items: [
              for (final j in parJour)
                BarreItem(
                  label: (j['date'] as String).substring(5),
                  valeur: _num(j['presences']),
                  texte: '${j['presences']}',
                ),
            ],
          ),
        ],
      ),
    );
  }
}