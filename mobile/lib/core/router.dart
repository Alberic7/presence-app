import 'package:go_router/go_router.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/admin/admin_home_screen.dart';
import '../screens/admin/cours_screen.dart';
import '../screens/admin/etudiants_screen.dart';
import '../screens/admin/import_screen.dart';
import '../screens/admin/salles_screen.dart';
import '../screens/auth/demarrage_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/otp_screen.dart';
import '../screens/enseignant/enseignant_dashboard_screen.dart';
import '../screens/enseignant/enseignant_home_screen.dart';
import '../screens/enseignant/export_screen.dart';
import '../screens/enseignant/seance_presences_screen.dart';
import '../screens/enseignant/seance_qr_screen.dart';
import '../screens/etudiant/etudiant_home_screen.dart';
import '../screens/etudiant/pointage_screen.dart';
import '../screens/etudiant/scan_qr_screen.dart';
import '../screens/etudiant/historique_screen.dart';
import '../screens/etudiant/etudiant_dashboard_screen.dart';
import 'session.dart';

/// Page à ouvrir à la place de [chemin], ou null si elle est permise. Chaque
/// rôle reste dans son espace : /etudiant, /enseignant ou /admin.
String? redirection(Session session, String chemin) {
  final cible = switch (session.etat) {
    EtatSession.inconnue => '/demarrage',
    EtatSession.deconnectee => '/login',
    EtatSession.codeAttendu => '/otp',
    EtatSession.connectee => '/${session.utilisateur!.role}/accueil',
  };

  final permis = session.etat == EtatSession.connectee
      ? chemin.startsWith('/${session.utilisateur!.role}/')
      : chemin == cible;

  return permis ? null : cible;
}

GoRouter creerRouter() => GoRouter(
      initialLocation: '/demarrage',
      refreshListenable: session,
      redirect: (context, state) => redirection(session, state.uri.path),
      routes: [
        GoRoute(
          path: '/demarrage',
          builder: (context, state) => const DemarrageScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/otp',
          builder: (context, state) => const OtpScreen(),
        ),
        GoRoute(
          path: '/etudiant/accueil',
          builder: (context, state) => const EtudiantHomeScreen(),
        ),
        GoRoute(
          path: '/etudiant/scan',
          builder: (context, state) => ScanQrScreen(
            seanceId: int.tryParse(state.uri.queryParameters['seance'] ?? ''),
          ),
        ),
        GoRoute(
          path: '/etudiant/pointage',
          // Sans QR scanné, il n'y a rien à envoyer.
          redirect: (context, state) => state.extra is ({int seanceId, String qr})
              ? null
              : '/etudiant/scan',
          builder: (context, state) {
            final scan = state.extra! as ({int seanceId, String qr});
            return PointageScreen(seanceId: scan.seanceId, qr: scan.qr);
          },
        ),
        GoRoute(
          path: '/etudiant/historique',
          builder: (context, state) => const HistoriqueScreen(),
        ),
        GoRoute(
          path: '/etudiant/dashboard',
          builder: (context, state) => const EtudiantDashboardScreen(),
        ),
        GoRoute(
          path: '/enseignant/accueil',
          builder: (context, state) => const EnseignantHomeScreen(),
        ),
        GoRoute(
          path: '/enseignant/seances/:id/qr',
          builder: (context, state) => SeanceQrScreen(
            seanceId: int.parse(state.pathParameters['id']!),
            titre: state.extra as String?,
          ),
        ),
        GoRoute(
          path: '/enseignant/dashboard',
          builder: (context, state) => const EnseignantDashboardScreen(),
        ),
        GoRoute(
          path: '/admin/accueil',
          builder: (context, state) => const AdminHomeScreen(),
        ),
        GoRoute(
          path: '/admin/dashboard',
          builder: (context, state) => const AdminDashboardScreen(),
        ),
        GoRoute(
          path: '/admin/cours',
          builder: (context, state) => const CoursScreen(),
        ),
        GoRoute(
          path: '/admin/etudiants',
          builder: (context, state) => const EtudiantsScreen(),
        ),
        GoRoute(
          path: '/admin/salles',
          builder: (context, state) => const SallesScreen(),
        ),
        GoRoute(
          path: '/admin/import',
          builder: (context, state) => const ImportScreen(),
        ),
        // Pages communes à l'enseignant et à l'administrateur.
        for (final espace in ['enseignant', 'admin']) ...[
          GoRoute(
            path: '/$espace/seances/:id/presences',
            builder: (context, state) => SeancePresencesScreen(
              seanceId: int.parse(state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: '/$espace/export',
            builder: (context, state) => ExportScreen(espace: espace),
          ),
        ],
      ],
    );
