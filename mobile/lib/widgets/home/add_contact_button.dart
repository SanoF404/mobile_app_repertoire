// Importe les widgets et composants graphiques de Flutter.
import 'package:flutter/material.dart';

// Importe les traductions de l'application (français et arabe).
import '../../l10n/app_localizations.dart';

// Importe les constantes contenant les noms des routes.
import '../../routes/route_names.dart';

/// Bouton flottant qui ouvre le formulaire d'ajout d'un contact.
class AddContactButton extends StatelessWidget {
  // Constructeur du widget.
  const AddContactButton({super.key});

  // Construit le bouton flottant.
  @override
  Widget build(BuildContext context) => FloatingActionButton.extended(
    // Au clic, navigue vers la route correspondant à l'ajout d'un contact.
    onPressed: () => Navigator.pushNamed(context, RouteNames.addContact),

    // Icône représentant l'ajout d'une personne.
    icon: const Icon(Icons.person_add_alt_1),

    // Texte traduit selon la langue actuellement sélectionnée.
    label: Text(AppLocalizations.of(context)!.addContact),
  );
}
