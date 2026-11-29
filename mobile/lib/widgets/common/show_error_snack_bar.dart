// Importe les widgets et composants graphiques de Flutter.
import 'package:flutter/material.dart';

// Importe le système de traduction de l'application.
import '../../l10n/app_localizations.dart';

// Importe l'extension qui transforme les erreurs techniques
// en messages compréhensibles et traduits.
import '../../l10n/error_messages.dart';

/// Affiche une erreur (réseau, doublon, session...)
/// traduite dans un SnackBar.
void showErrorSnackBar(BuildContext context, Object error) {
  // Récupère le gestionnaire de messages temporaires
  // associé à la structure Scaffold de l'écran.
  ScaffoldMessenger.of(context).showSnackBar(
    // Crée un SnackBar contenant le message d'erreur traduit.
    SnackBar(
      content: Text(
        // Transforme l'erreur technique en texte compréhensible.
        AppLocalizations.of(context)!.messageFor(error),
      ),
    ),
  );
}
