// Importe les widgets et composants graphiques de Flutter.
import 'package:flutter/material.dart';

// Importe le système de traduction de l'application.
import '../../l10n/app_localizations.dart';

/// État "liste vide" : invitation à ajouter un contact
/// ou affichage d'un message lorsqu'une recherche ne retourne rien.
class ContactsEmptyState extends StatelessWidget {
  // Constructeur avec un paramètre obligatoire.
  const ContactsEmptyState({super.key, required this.isSearching});

  /// Indique si l'utilisateur est actuellement en train d'effectuer une recherche.
  final bool isSearching;

  // Construit le widget.
  @override
  Widget build(BuildContext context) {
    // Récupère les textes traduits selon la langue active.
    final strings = AppLocalizations.of(context)!;

    // Centre le message horizontalement et verticalement.
    return Center(
      child: Padding(
        // Ajoute un espace intérieur de 24 pixels sur tous les côtés.
        padding: const EdgeInsets.all(24),

        child: Text(
          // Affiche un message différent selon la situation :
          // recherche sans résultat ou liste réellement vide.
          isSearching ? strings.noResults : strings.empty,

          // Centre le texte à l'intérieur de son espace disponible.
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
