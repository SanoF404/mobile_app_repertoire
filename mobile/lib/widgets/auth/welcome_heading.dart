import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';

/// Titre « Bienvenue » et sous-titre de l'écran de connexion.
class WelcomeHeading extends StatelessWidget {
  const WelcomeHeading({super.key});

  @override
  Widget build(BuildContext context) {
    // Récupère les textes correspondant à la langue actuellement sélectionnée.
    final strings = AppLocalizations.of(context)!;

    // Column organise les deux textes verticalement.
    return Column(
      // La colonne prend uniquement la hauteur nécessaire à ses éléments.
      mainAxisSize: MainAxisSize.min,

      // Aligne les textes sur le côté gauche.
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Affiche le titre principal traduit.
        Text(
          strings.welcome,
          style: const TextStyle(
            fontSize: 43,
            fontWeight: FontWeight.w800,
            color: AppColors.navy,
            letterSpacing: -1,
          ),
        ),

        // Ajoute un espace vertical de 4 pixels logiques.
        const SizedBox(height: 4),

        // Affiche le sous-titre traduit.
        Text(
          strings.getStarted,
          style: const TextStyle(fontSize: 22, color: AppColors.text),
        ),
      ],
    );
  }
}
