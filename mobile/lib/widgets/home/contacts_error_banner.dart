import 'package:flutter/material.dart';

// Importe les traductions de l'application.
import '../../l10n/app_localizations.dart';

// Importe l'extension qui transforme les exceptions
// en messages compréhensibles et traduits.
import '../../l10n/error_messages.dart';

/// Bandeau d'erreur affiché au-dessus d'une liste déjà chargée.
class ContactsErrorBanner extends StatelessWidget {
  // Constructeur recevant l'erreur et l'action de nouvelle tentative.
  const ContactsErrorBanner({
    super.key,
    required this.error,
    required this.onRetry,
  });

  // Erreur reçue du widget parent.
  // Object permet de recevoir différents types d'erreurs.
  final Object error;

  // Fonction appelée lorsque l'utilisateur appuie sur Réessayer.
  final VoidCallback onRetry;

  /// Construit le bandeau d'erreur.
  @override
  Widget build(BuildContext context) {
    // Récupère les textes traduits dans la langue actuelle.
    final strings = AppLocalizations.of(context)!;

    return Container(
      // Utilise la couleur prévue par le thème pour les messages d'erreur.
      color: Theme.of(context).colorScheme.errorContainer,

      // Définit les espacements horizontaux du bandeau.
      padding: const EdgeInsetsDirectional.only(start: 16, end: 8),

      // Organise le message et le bouton horizontalement.
      child: Row(
        children: [
          // Occupe l'espace disponible et affiche le message d'erreur.
          Expanded(child: Text(strings.messageFor(error))),

          // Bouton permettant de relancer l'opération qui a échoué.
          TextButton(onPressed: onRetry, child: Text(strings.retry)),
        ],
      ),
    );
  }
}
