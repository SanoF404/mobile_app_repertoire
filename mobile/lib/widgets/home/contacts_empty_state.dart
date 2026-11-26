import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// État "liste vide" : invitation à ajouter, ou "aucun résultat" en recherche.
class ContactsEmptyState extends StatelessWidget {
  const ContactsEmptyState({super.key, required this.isSearching});

  final bool isSearching;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          isSearching ? strings.noResults : strings.empty,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
