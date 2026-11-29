// Importe les widgets et composants graphiques de Flutter.
import 'package:flutter/material.dart';

// Importe les traductions de l'application.
import '../../l10n/app_localizations.dart';

// Importe le modèle Contact.
import '../../models/contact.dart';

/// Demande confirmation avant de supprimer un contact.
/// Renvoie true si l'utilisateur confirme
/// (utilisée par la liste et le détail).
Future<bool> confirmDeleteContact(BuildContext context, Contact contact) async {
  // Récupère les textes correspondant à la langue active.
  final strings = AppLocalizations.of(context)!;

  // Affiche une boîte de dialogue et attend la réponse de l'utilisateur.
  return await showDialog<bool>(
        context: context,

        // Construit le contenu de la boîte de dialogue.
        builder: (dialogContext) => AlertDialog(
          // Titre de la boîte de dialogue.
          title: Text(strings.confirmDelete),

          // Affiche le nom complet du contact concerné.
          content: Text(contact.nomComplet),

          // Contient les boutons d'action.
          actions: [
            // Bouton permettant d'annuler la suppression.
            TextButton(
              // Ferme la boîte de dialogue et renvoie false.
              onPressed: () => Navigator.pop(dialogContext, false),

              // Texte traduit du bouton.
              child: Text(strings.cancel),
            ),

            // Bouton permettant de confirmer la suppression.
            TextButton(
              // Ferme la boîte de dialogue et renvoie true.
              onPressed: () => Navigator.pop(dialogContext, true),

              // Texte traduit du bouton.
              child: Text(strings.delete),
            ),
          ],
        ),
      ) ??
      // Si aucune valeur n'est renvoyée (par exemple, fermeture
      // de la boîte de dialogue), considère la réponse comme un refus.
      false;
}
