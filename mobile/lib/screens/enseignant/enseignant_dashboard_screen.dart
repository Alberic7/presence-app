import 'package:material_ui/material_ui.dart';
import '../../core/formats.dart';
import '../../services/dashboard_service.dart';
import '../../widgets/chart_widgets.dart';
import '../../widgets/page_chargee.dart';
import '../../widgets/stat_card.dart';

class EnseignantDashboardScreen extends StatelessWidget {
  const EnseignantDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageChargee(
      titre: 'Tableau de bord',
      charger: DashboardService().enseignant,
      corps: (data, _) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          GrilleStats([
            StatCard(
              titre: 'Cours',
              valeur: data.texte('cours'),
              icone: Icons.menu_book,
            ),
            StatCard(
              titre: 'Étudiants',
              valeur: data.texte('etudiants'),
              icone: Icons.people,
              couleur: Colors.teal,
            ),
            StatCard(
              titre: 'Séances terminées',
              valeur: data.texte('seances_terminees'),
              icone: Icons.event_available,
              couleur: Colors.deepOrange,
            ),
            StatCard(
              titre: 'Taux de présence',
              valeur: formatTaux(data.indicateurs['taux_presence']),
              icone: Icons.percent,
              couleur: Colors.green,
            ),
          ]),
          BarresHorizontales(
            titre: 'Présence par cours',
            max: 100,
            items: [
              for (final c in data.liste('par_cours'))
                BarreItem.taux(c['code'] as String, c['taux'] as num?),
            ],
          ),
          BarresVerticales(
            titre: 'Dernières séances (% de présents)',
            max: 100,
            items: [
              for (final s in data.liste('dernieres_seances'))
                BarreItem.taux(
                  formatJour(DateTime.parse(s['debut'] as String).toLocal()),
                  s['taux'] as num?,
                  detail: s['code'] as String,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
