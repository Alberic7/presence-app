import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

/// Barre du bas, commune aux pages de l'espace étudiant.
class EtudiantNavBar extends StatelessWidget {
  final int index;

  const EtudiantNavBar({super.key, required this.index});

  static const _routes = [
    '/etudiant/accueil',
    '/etudiant/scan',
    '/etudiant/historique',
    '/etudiant/dashboard',
  ];

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: index,
      selectedItemColor: const Color(0xFF5B4BDB),
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      onTap: (i) {
        if (i != index) context.go(_routes[i]);
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          label: 'Accueil',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.qr_code_scanner),
          label: 'Pointage',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.history),
          label: 'Historique',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.bar_chart),
          label: 'Stats',
        ),
      ],
    );
  }
}
