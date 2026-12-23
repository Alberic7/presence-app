import 'package:material_ui/material_ui.dart';
import '../../core/formats.dart';
import '../../services/dashboard_service.dart';
import '../../widgets/chart_widgets.dart';
import '../../widgets/page_chargee.dart';
import '../../widgets/stat_card.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageChargee(
      titre: 'Tableau de bord',
      charger: DashboardService().admin,
      corps: (data, _) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          GrilleStats([
            StatCard(
              titre: 'Étudiants',
              valeur: data.texte('etudiants'),
              icone: Icons.people,
            ),
            StatCard(
              titre: 'Enseignants',
              valeur: data.texte('enseignants'),
              icone: Icons.school,
              couleur: Colors.teal,
            ),
            StatCard(
              titre: 'Cours',
              valeur: data.texte('cours'),
              icone: Icons.menu_book,
              couleur: Colors.deepOrange,
            ),
            StatCard(
              titre: 'Taux de présence',
              valeur: formatTaux(data.indicateurs['taux_presence']),
              icone: Icons.percent,
              couleur: Colors.green,
            ),
            StatCard(
              titre: 'Pointages refusés (7 jours)',
              valeur: data.texte('pointages_refuses'),
              icone: Icons.block,
              couleur: Colors.red,
            ),
          ]),
          BarresHorizontales(
            titre: 'Présence par filière',
            max: 100,
            items: [
              for (final f in data.liste('par_filiere'))
                BarreItem.taux(f['nom'] as String, f['taux'] as num?),
            ],
          ),
          BarresVerticales(
            titre: 'Présences par jour',
            items: [
              for (final j in data.liste('presences_par_jour'))
                BarreItem(
                  label: formatJour(DateTime.parse(j['date'] as String)),
                  valeur: (j['presences'] as num).toDouble(),
                  texte: '${j['presences']}',
                ),
            ],
          ),
        ],
      ),
    );
  }
}
