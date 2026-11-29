import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Boutons Modifier et Supprimer de l'écran de détail.
class ContactDetailActions extends StatelessWidget {
  const ContactDetailActions({
    super.key,
    required this.onEdit,
    required this.onDelete,
  });

  // Fonction appelée lorsque l'utilisateur appuie sur Modifier.
  final VoidCallback onEdit;

  // Fonction appelée lorsque l'utilisateur appuie sur Supprimer.
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    // Récupère les textes correspondant à la langue actuelle.
    final strings = AppLocalizations.of(context)!;

    return Column(
      // La colonne prend uniquement la hauteur nécessaire.
      mainAxisSize: MainAxisSize.min,
      children: [
        // Bouton rempli avec une icône pour modifier le contact.
        FilledButton.icon(
          onPressed: onEdit,
          icon: const Icon(Icons.edit),
          label: Text(strings.edit),
        ),

        // Espace vertical entre les deux boutons.
        const SizedBox(height: 12),

        // Bouton avec contour pour supprimer le contact.
        OutlinedButton.icon(
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline),
          label: Text(strings.delete),
        ),
      ],
    );
  }
}
