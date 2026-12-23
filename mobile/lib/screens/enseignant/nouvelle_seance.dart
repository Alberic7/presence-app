import 'package:material_ui/material_ui.dart';
import '../../core/exceptions.dart';
import '../../core/formats.dart';
import '../../models/cours.dart';
import '../../services/seance_service.dart';
import '../../widgets/dialogue_formulaire.dart';

/// Horaires proposés : le prochain créneau de l'emploi du temps, ou deux heures
/// à partir de maintenant si le cours n'en a pas.
({DateTime debut, DateTime fin}) horairesProposes(
    Cours cours, DateTime maintenant) {
  final creneaux = [for (final c in cours.creneaux) c.prochain(maintenant)]
    ..sort((a, b) => a.debut.compareTo(b.debut));
  if (creneaux.isNotEmpty) return creneaux.first;

  final debut = DateTime(maintenant.year, maintenant.month, maintenant.day,
      maintenant.hour, maintenant.minute);
  return (debut: debut, fin: debut.add(const Duration(hours: 2)));
}

/// Formulaire de création d'une séance. Retourne true si elle a été créée.
Future<bool> nouvelleSeance(
  BuildContext context,
  SeanceService service,
  List<Cours> cours,
) {
  var choisi = cours.first;
  var (:debut, :fin) = horairesProposes(choisi, DateTime.now());

  Future<void> choisirJour(VoidCallback rafraichir) async {
    final maintenant = DateTime.now();
    final jour = await showDatePicker(
      context: context,
      initialDate: debut,
      firstDate: DateTime(maintenant.year, maintenant.month, maintenant.day),
      lastDate: DateTime(maintenant.year + 1, maintenant.month, maintenant.day),
    );
    if (jour == null) return;
    DateTime a(DateTime heure) => DateTime(
        jour.year, jour.month, jour.day, heure.hour, heure.minute);
    debut = a(debut);
    fin = a(fin);
    rafraichir();
  }

  Future<DateTime?> choisirHeure(DateTime actuelle) async {
    final heure = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(actuelle),
    );
    return heure == null
        ? null
        : DateTime(debut.year, debut.month, debut.day, heure.hour, heure.minute);
  }

  return DialogueFormulaire(
    titre: 'Nouvelle séance',
    champs: (rafraichir) => [
      DropdownButtonFormField<Cours>(
        initialValue: choisi,
        isExpanded: true,
        decoration: const InputDecoration(labelText: 'Cours'),
        items: [
          for (final c in cours)
            DropdownMenuItem(
              value: c,
              child: Text(c.titre, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (c) {
          choisi = c!;
          (:debut, :fin) = horairesProposes(choisi, DateTime.now());
          rafraichir();
        },
      ),
      const SizedBox(height: 8),
      _LigneChoix(
        icone: Icons.calendar_today,
        titre: 'Jour',
        valeur: formatDate(debut),
        onTap: () => choisirJour(rafraichir),
      ),
      _LigneChoix(
        icone: Icons.schedule,
        titre: 'Début',
        valeur: formatHeure(debut),
        onTap: () async {
          debut = await choisirHeure(debut) ?? debut;
          rafraichir();
        },
      ),
      _LigneChoix(
        icone: Icons.schedule,
        titre: 'Fin',
        valeur: formatHeure(fin),
        onTap: () async {
          fin = await choisirHeure(fin) ?? fin;
          rafraichir();
        },
      ),
    ],
    onEnregistrer: () async {
      if (!fin.isAfter(debut)) {
        throw const AppException('L\'heure de fin doit suivre l\'heure de début.');
      }
      if (!fin.isAfter(DateTime.now())) {
        throw const AppException('Cette séance est déjà passée.');
      }
      await service.creer(coursId: choisi.id, debut: debut, fin: fin);
    },
  ).ouvrir(context);
}

class _LigneChoix extends StatelessWidget {
  final IconData icone;
  final String titre;
  final String valeur;
  final VoidCallback onTap;

  const _LigneChoix({
    required this.icone,
    required this.titre,
    required this.valeur,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icone),
      title: Text(titre),
      trailing: Text(valeur, style: Theme.of(context).textTheme.titleMedium),
      onTap: onTap,
    );
  }
}
