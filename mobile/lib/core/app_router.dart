import 'package:go_router/go_router.dart';
import '../screens/auth/login_page.dart';
import '../screens/auth/otp_page.dart';
import '../screens/etudiant/accueil_etudiant_screen.dart';
import '../screens/etudiant/pointage_screen.dart';
import '../screens/etudiant/historique_screen.dart';
import '../screens/etudiant/dashboard_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/otp',
      name: 'otp',
      builder: (context, state) => const OtpPage(),
    ),
    GoRoute(
      path: '/etudiant/accueil',
      name: 'accueil',
      builder: (context, state) => const AccueilEtudiantScreen(),
    ),
    GoRoute(
      path: '/etudiant/pointage',
      name: 'pointage',
      builder: (context, state) => const PointageScreen(),
    ),
    GoRoute(
      path: '/etudiant/historique',
      name: 'historique',
      builder: (context, state) => const HistoriqueScreen(),
    ),
    GoRoute(
      path: '/etudiant/dashboard',
      name: 'dashboard',
      builder: (context, state) => const DashboardScreen(),
    ),
  ],
);