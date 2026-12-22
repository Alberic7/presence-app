import 'package:go_router/go_router.dart';
import '../screens/accueil_provisoire_screen.dart';
import '../screens/auth/demarrage_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/otp_screen.dart';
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
        // Saandiyath (P4) : remplacer par EnseignantHomeScreen et AdminHomeScreen.
        GoRoute(
          path: '/enseignant/accueil',
          builder: (context, state) =>
              const AccueilProvisoireScreen(titre: 'Espace enseignant'),
        ),
        GoRoute(
          path: '/admin/accueil',
          builder: (context, state) =>
              const AccueilProvisoireScreen(titre: 'Administration'),
        ),
      ],
    );
