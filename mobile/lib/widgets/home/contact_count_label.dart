import 'package:flutter/material.dart';

// Importe les traductions de l'application.
import '../../l10n/app_localizations.dart';

/// Widget affichant le nombre de contacts.
/// Le pluriel est automatiquement géré selon la langue.
class ContactCountLabel extends StatelessWidget {
  // Constructeur recevant le nombre de contacts à afficher.
  const ContactCountLabel({super.key, required this.count});

  // Nombre de contacts transmis par le widget parent.
  final int count;

  /// Construit l'affichage du compteur.
  @override
  Widget build(BuildContext context) => Padding(
    // Ajoute un espacement horizontal qui respecte le sens de lecture.
    padding: const EdgeInsetsDirectional.only(start: 16, end: 16),
    child: Align(
      // Aligne le texte au début de la ligne.
      // À gauche en français et à droite en arabe.
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        // Récupère le texte traduit avec le nombre de contacts.
        // La règle de pluriel dépend de la langue sélectionnée.
        AppLocalizations.of(context)!.contactCount(count),

        // Utilise le style de texte secondaire du thème de l'application.
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ),
  );
}
