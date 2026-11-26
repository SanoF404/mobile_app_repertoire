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

  final bool saving;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: saving ? null : onPressed,
    child: saving
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(AppLocalizations.of(context)!.save),
  );
}
