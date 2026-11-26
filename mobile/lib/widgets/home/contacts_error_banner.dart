import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/error_messages.dart';

/// Bandeau d'erreur affiché au-dessus d'une liste déjà chargée.
class ContactsErrorBanner extends StatelessWidget {
  const ContactsErrorBanner({
    super.key,
    required this.error,
    required this.onRetry,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Container(
      color: Theme.of(context).colorScheme.errorContainer,
      padding: const EdgeInsetsDirectional.only(start: 16, end: 8),
      child: Row(
        children: [
          Expanded(child: Text(strings.messageFor(error))),
          TextButton(onPressed: onRetry, child: Text(strings.retry)),
        ],
      ),
    );
  }
}
