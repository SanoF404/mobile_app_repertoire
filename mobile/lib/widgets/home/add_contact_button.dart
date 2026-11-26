import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../routes/route_names.dart';

/// Bouton flottant qui ouvre le formulaire d'ajout.
class AddContactButton extends StatelessWidget {
  const AddContactButton({super.key});

  @override
  Widget build(BuildContext context) => FloatingActionButton.extended(
    onPressed: () => Navigator.pushNamed(context, RouteNames.addContact),
    icon: const Icon(Icons.person_add_alt_1),
    label: Text(AppLocalizations.of(context)!.addContact),
  );
}
