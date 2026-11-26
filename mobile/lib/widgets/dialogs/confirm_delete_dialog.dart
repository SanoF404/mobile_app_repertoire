import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/contact.dart';

/// Demande confirmation avant de supprimer un contact.
/// Renvoie true si l'utilisateur confirme (utilisée par la liste et le détail).
Future<bool> confirmDeleteContact(BuildContext context, Contact contact) async {
  final strings = AppLocalizations.of(context)!;
  return await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(strings.confirmDelete),
          content: Text(contact.nomComplet),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(strings.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(strings.delete),
            ),
          ],
        ),
      ) ??
      false;
}
