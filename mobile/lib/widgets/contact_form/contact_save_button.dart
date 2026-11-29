import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Bouton Enregistrer : désactivé et remplacé par un indicateur pendant
/// l'enregistrement.
class ContactSaveButton extends StatelessWidget {
  const ContactSaveButton({
    super.key,
    required this.saving,
    required this.onPressed,
  });

  // Indique si l'enregistrement du contact est en cours.
  final bool saving;

  // Fonction exécutée lorsque l'utilisateur appuie sur le bouton.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    // Désactive le bouton pendant l'enregistrement.
    // Sinon, exécute la fonction fournie par le widget parent.
    onPressed: saving ? null : onPressed,

    // Affiche un indicateur de chargement ou le texte Enregistrer.
    child: saving
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(AppLocalizations.of(context)!.save),
  );
}
