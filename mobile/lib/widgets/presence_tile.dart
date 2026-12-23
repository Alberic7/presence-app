import 'package:material_ui/material_ui.dart';

class PresenceTile extends StatelessWidget {
  final String nomEtudiant;
  final String heure;
  final String statut; // 'valide', 'suspect' ou 'absent'
  final String? motif;
  final VoidCallback? onTap;

  const PresenceTile({
    super.key,
    required this.nomEtudiant,
    required this.heure,
    required this.statut,
    this.motif,
    this.onTap,
  });

  Color get _couleur {
    switch (statut) {
      case 'suspect':
        return Colors.orange;
      case 'absent':
        return Colors.red;
      default:
        return Colors.green;
    }
  }

  IconData get _icone {
    switch (statut) {
      case 'suspect':
        return Icons.warning_amber_rounded;
      case 'absent':
        return Icons.cancel;
      default:
        return Icons.check_circle;
    }
  }

  String get _libelle {
    switch (statut) {
      case 'suspect':
        return 'Suspect';
      case 'absent':
        return 'Absent';
      default:
        return 'Présent';
    }
  }

  @override
  Widget build(BuildContext context) {
    final couleur = _couleur;

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: couleur.withAlpha(40),
          child: Icon(_icone, color: couleur),
        ),
        title: Text(nomEtudiant,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(motif != null ? '$heure • $motif' : heure),
        trailing: Chip(
          label: Text(_libelle),
          backgroundColor: couleur.withAlpha(30),
          side: BorderSide(color: couleur),
        ),
      ),
    );
  }
}
