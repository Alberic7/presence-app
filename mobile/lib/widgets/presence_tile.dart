import 'package:flutter/material.dart';

class PresenceTile extends StatelessWidget {
  final String nomEtudiant;
  final String heure;
  final String statut; // 'valide' ou 'suspect'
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

  bool get _suspect => statut == 'suspect';

  @override
  Widget build(BuildContext context) {
    final couleur = _suspect ? Colors.orange : Colors.green;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: couleur.withAlpha(40),
          child: Icon(
            _suspect ? Icons.warning_amber_rounded : Icons.check_circle,
            color: couleur,
          ),
        ),
        title: Text(nomEtudiant,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          _suspect && motif != null ? '$heure • $motif' : heure,
        ),
        trailing: Chip(
          label: Text(_suspect ? 'Suspect' : 'Valide'),
          backgroundColor: couleur.withAlpha(30),
          side: BorderSide(color: couleur),
        ),
      ),
    );
  }
}