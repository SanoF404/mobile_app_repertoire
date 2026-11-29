import 'package:flutter/material.dart';

// Importe les traductions de l'application.
import '../../l10n/app_localizations.dart';

/// Champ de recherche placé au-dessus de la liste des contacts.
class ContactSearchField extends StatelessWidget {
  // Constructeur recevant le contrôleur et la fonction appelée lors de la saisie.
  const ContactSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  // Contrôleur permettant au parent de lire et gérer le texte saisi.
  final TextEditingController controller;

  // Fonction appelée à chaque modification du texte.
  // Elle transmet la nouvelle valeur sous forme de String.
  final ValueChanged<String> onChanged;

  /// Construit le champ de recherche.
  @override
  Widget build(BuildContext context) => Padding(
    // Ajoute des espacements autour du champ de recherche.
    // Les valeurs start et end respectent le sens de lecture.
    padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 8),
    child: TextField(
      // Associe le champ au contrôleur fourni par HomeScreen.
      controller: controller,

      // Transmet chaque nouvelle saisie au widget parent.
      onChanged: onChanged,

      // Configure l'apparence du champ.
      decoration: InputDecoration(
        // Affiche une icône de recherche au début du champ.
        prefixIcon: const Icon(Icons.search),

        // Affiche le texte indicatif traduit.
        hintText: AppLocalizations.of(context)!.search,

        // Affiche une bordure autour du champ.
        border: const OutlineInputBorder(),
      ),
    ),
  );
}
