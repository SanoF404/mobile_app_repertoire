import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Boîte de dialogue d'erreur de l'écran d'inscription.
void showSignUpErrorDialog(BuildContext context, String message) {
  // Récupère les textes traduits selon la langue sélectionnée.
  final strings = AppLocalizations.of(context)!;

  // Affiche une boîte de dialogue sans valeur de retour.
  showDialog<void>(
    context: context,

    // Construit le contenu de la boîte de dialogue.
    builder: (dialogContext) => AlertDialog(
      // Titre indiquant que l'inscription a échoué.
      title: Text(strings.signUpFailed),

      // Affiche le message d'erreur transmis à la fonction.
      content: Text(message),

      // Liste des boutons disponibles dans la boîte de dialogue.
      actions: [
        TextButton(
          // Ferme la boîte de dialogue lorsque l'utilisateur appuie sur OK.
          onPressed: () => Navigator.of(dialogContext).pop(),

          // Texte du bouton traduit.
          child: Text(strings.ok),
        ),
      ],
    ),
  );
}
