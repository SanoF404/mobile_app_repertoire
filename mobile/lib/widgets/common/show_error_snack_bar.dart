import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/error_messages.dart';

/// Affiche une erreur (réseau, doublon, session...) traduite dans un SnackBar.
void showErrorSnackBar(BuildContext context, Object error) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(AppLocalizations.of(context)!.messageFor(error))),
  );
}
