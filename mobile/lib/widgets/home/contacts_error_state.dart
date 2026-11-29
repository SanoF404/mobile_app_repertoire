// Importe les widgets et composants graphiques de Flutter.
import 'package:flutter/material.dart';

// Importe les traductions de l'application.
import '../../l10n/app_localizations.dart';

// Importe l'extension qui transforme les erreurs techniques
// en messages compréhensibles et traduits.
import '../../l10n/error_messages.dart';

/// État "erreur" plein écran : message explicatif et bouton Réessayer.
class ContactsErrorState extends StatelessWidget {
  // Constructeur avec deux paramètres obligatoires.
  const ContactsErrorState({
    super.key,
    required this.error,
    required this.onRetry,
  });

  /// Erreur reçue depuis le composant parent.
  /// Object permet de recevoir différents types d'erreurs.
  final Object error;

  /// Fonction à exécuter lorsque l'utilisateur appuie sur Réessayer.
  final VoidCallback onRetry;

  // Construit l'interface de l'état d'erreur.
  @override
  Widget build(BuildContext context) {
    // Récupère les traductions correspondant à la langue active.
    final strings = AppLocalizations.of(context)!;

    // Centre le contenu de l'écran.
    return Center(
      child: Padding(
        // Ajoute une marge intérieure de 24 pixels.
        padding: const EdgeInsets.all(24),

        child: Column(
          // La colonne prend uniquement la hauteur nécessaire à son contenu.
          mainAxisSize: MainAxisSize.min,

          // Organise les widgets verticalement.
          children: [
            // Icône indiquant un problème de connexion ou de serveur.
            const Icon(Icons.cloud_off, size: 48),

            // Espace vertical de 12 pixels entre l'icône et le message.
            const SizedBox(height: 12),

            // Convertit l'erreur technique en message compréhensible
            // et l'affiche au centre.
            Text(strings.messageFor(error), textAlign: TextAlign.center),

            // Espace vertical de 12 pixels avant le bouton.
            const SizedBox(height: 12),

            // Bouton permettant de relancer le chargement.
            FilledButton(
              // Exécute la fonction fournie par le composant parent.
              onPressed: onRetry,

              // Texte du bouton traduit selon la langue active.
              child: Text(strings.retry),
            ),
          ],
        ),
      ),
    );
  }
}
