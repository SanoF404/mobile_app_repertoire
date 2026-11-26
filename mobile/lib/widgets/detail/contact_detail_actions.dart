import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Boutons Modifier et Supprimer de l'écran de détail.
class ContactDetailActions extends StatelessWidget {
  const ContactDetailActions({
    super.key,
    required this.onEdit,
    required this.onDelete,
  });

  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FilledButton.icon(
          onPressed: onEdit,
          icon: const Icon(Icons.edit),
          label: Text(strings.edit),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline),
          label: Text(strings.delete),
        ),
      ],
    );
  }
}
