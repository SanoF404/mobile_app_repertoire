import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Champ de recherche placé au-dessus de la liste.
class ContactSearchField extends StatelessWidget {
  const ContactSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 8),
    child: TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search),
        hintText: AppLocalizations.of(context)!.search,
        border: const OutlineInputBorder(),
      ),
    ),
  );
}
