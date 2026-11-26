import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Boîte de dialogue d'erreur de l'écran d'inscription.
void showSignUpErrorDialog(BuildContext context, String message) {
  final strings = AppLocalizations.of(context)!;
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(strings.signUpFailed),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(strings.ok),
        ),
      ],
    ),
  );
}
