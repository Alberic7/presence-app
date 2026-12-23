import 'package:material_ui/material_ui.dart';
import '../../data/donnees_factices.dart';
import '../../models/dashboard_data.dart';
import '../../widgets/chart_widgets.dart';
import '../../widgets/stat_card.dart';

class EnseignantDashboardScreen extends StatelessWidget {
  const EnseignantDashboardScreen({super.key});

  double? _num(dynamic v) => (v as num?)?.toDouble();

  String _pourcent(double? v) => v == null ? '–' : '${v.toStringAsFixed(0)} %';

  String _jour(String iso) {
    final d = DateTime.parse(iso).toLocal();
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    // TODO: remplacer par GET /dashboard/enseignant (dashboard_service)
    final data = DashboardData.fromJson(dashboardEnseignantFactice);
    final parCours = data.graphiques['par_cours'] ?? [];
    final dernieres = data.graphiques['dernieres_seances'] ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('Tableau de bord')),
      body: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          StatCard(
              titre: 'Cours',
              valeur: data.texte('cours'),
              icone: Icons.menu_book),
          StatCard(
              titre: 'Étudiants',
              valeur: data.texte('etudiants'),
              icone: Icons.people,
              couleur: Colors.teal),
          StatCard(
              titre: 'Séances terminées',
              valeur: data.texte('seances_terminees'),
              icone: Icons.event_available,
              couleur: Colors.deepOrange),
          StatCard(
              titre: 'Taux de présence',
              valeur: data.texte('taux_presence', suffixe: ' %'),
              icone: Icons.percent,
              couleur: Colors.green),
          BarresHorizontales(
            titre: 'Présence par cours',
            max: 100,
            items: [
              for (final c in parCours)
                BarreItem(
                  label: c['code'] as String,
                  valeur: _num(c['taux']),
                  texte: _pourcent(_num(c['taux'])),
                ),
            ],
          ),
          BarresHorizontales(
            titre: 'Dernières séances',
            max: 100,
            items: [
              for (final s in dernieres)
                BarreItem(
                  label: '${s['code']} ${_jour(s['debut'] as String)}',
                  valeur: _num(s['taux']),
                  texte: _pourcent(_num(s['taux'])),
                ),
            ],
          ),
        ],
      ),
    );
  }
}