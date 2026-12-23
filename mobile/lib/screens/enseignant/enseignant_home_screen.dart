import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/formats.dart';
import '../../models/cours.dart';
import '../../models/seance.dart';
import '../../services/auth_service.dart';
import '../../services/seance_service.dart';
import '../../widgets/dialogues.dart';
import '../../widgets/menu_tile.dart';
import '../../widgets/page_chargee.dart';
import 'nouvelle_seance.dart';

class EnseignantHomeScreen extends StatefulWidget {
  const EnseignantHomeScreen({super.key});

  @override
  State<EnseignantHomeScreen> createState() => _EnseignantHomeScreenState();
}

class _EnseignantHomeScreenState extends State<EnseignantHomeScreen> {
  final _service = SeanceService();

  Future<(List<Seance>, List<Cours>)> _charger() async =>
      (await _service.getSeances(), await _service.getCours());

  Future<void> _nouvelle(
      List<Cours> cours, Future<void> Function() recharger) async {
    if (cours.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Aucun cours. L\'administrateur doit d\'abord en créer.'),
      ));
      return;
    }
    if (await nouvelleSeance(context, _service, cours)) await recharger();
  }

  Future<void> _ouvrir(Seance s, Future<void> Function() recharger) async {
    final ok = await executer(context, () => _service.ouvrir(s.id));
    if (ok && mounted) await _afficherQr(s, recharger);
  }

  Future<void> _afficherQr(Seance s, Future<void> Function() recharger) async {
    await context.push('/enseignant/seances/${s.id}/qr', extra: s.titre);
    if (mounted) await recharger();
  }

  Future<void> _fermer(Seance s, Future<void> Function() recharger) async {
    final ok = await confirmer(
      context,
      'Fermer la séance ?',
      'Une séance fermée ne peut pas être rouverte. Les étudiants ne pourront plus pointer.',
    );
    if (!ok || !mounted) return;
    if (await executer(context, () => _service.fermer(s.id))) await recharger();
  }

  @override
  Widget build(BuildContext context) {
    return PageChargee(
      titre: 'Mon espace enseignant',
      charger: _charger,
      actions: [
        IconButton(
          onPressed: () => AuthService().logout(),
          tooltip: 'Se déconnecter',
          icon: const Icon(Icons.logout),
        ),
      ],
      bouton: (donnees, recharger) => FloatingActionButton.extended(
        onPressed: () => _nouvelle(donnees.$2, recharger),
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle séance'),
      ),
      corps: (donnees, recharger) => ListView(
        // Place en bas pour le bouton flottant.
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
        children: [
          const _Titre('Mes séances'),
          if (donnees.$1.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'Aucune séance en cours ou à venir.',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          for (final s in donnees.$1) _carte(s, recharger),
          const SizedBox(height: 12),
          const _Titre('Accès rapide'),
          const MenuTile(
            icone: Icons.bar_chart,
            titre: 'Tableau de bord',
            details: 'Présence dans mes cours',
            route: '/enseignant/dashboard',
          ),
          const MenuTile(
            icone: Icons.file_download_outlined,
            titre: 'Séances terminées',
            details: 'Présences et export PDF ou CSV',
            route: '/enseignant/export',
          ),
        ],
      ),
    );
  }

  Widget _carte(Seance s, Future<void> Function() recharger) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.titre,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 8),
                _Statut(s),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              formatCreneau(s.debut, s.fin),
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (s.ouverteA == null)
                  FilledButton.icon(
                    onPressed: () => _ouvrir(s, recharger),
                    icon: const Icon(Icons.lock_open),
                    label: const Text('Ouvrir'),
                  ),
                if (s.estOuverte)
                  FilledButton.icon(
                    onPressed: () => _afficherQr(s, recharger),
                    icon: const Icon(Icons.qr_code),
                    label: const Text('Afficher le QR'),
                  ),
                if (s.ouverteA != null)
                  OutlinedButton.icon(
                    onPressed: () =>
                        context.push('/enseignant/seances/${s.id}/presences'),
                    icon: const Icon(Icons.people_outline),
                    label: const Text('Présences'),
                  ),
                if (s.estOuverte)
                  OutlinedButton.icon(
                    onPressed: () => _fermer(s, recharger),
                    icon: const Icon(Icons.lock_outline),
                    label: const Text('Fermer'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Titre extends StatelessWidget {
  final String texte;

  const _Titre(this.texte);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Text(
        texte,
        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _Statut extends StatelessWidget {
  final Seance seance;

  const _Statut(this.seance);

  @override
  Widget build(BuildContext context) {
    final (texte, couleur) = seance.estTerminee
        ? ('Terminée', Colors.grey)
        : seance.estOuverte
            ? ('En cours', Colors.green)
            : ('À ouvrir', Colors.orange);

    return Chip(
      label: Text(texte, style: TextStyle(color: couleur)),
      backgroundColor: couleur.withValues(alpha: 0.12),
      side: BorderSide(color: couleur),
      visualDensity: VisualDensity.compact,
    );
  }
}
