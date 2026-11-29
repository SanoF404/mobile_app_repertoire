import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';

/// Icône et titre en haut de l'écran de création de compte.
class SignUpHeader extends StatelessWidget {
  const SignUpHeader({super.key});

  @override
  Widget build(BuildContext context) => Column(
    // La colonne prend uniquement la hauteur nécessaire à ses éléments.
    mainAxisSize: MainAxisSize.min,
    children: [
      // Icône représentant la création d'un nouveau compte.
      const Icon(
        Icons.person_add_alt_1_rounded,
        size: 58,
        color: AppColors.navy,
      ),

      // Espace vertical de 12 pixels logiques entre l'icône et le titre.
      const SizedBox(height: 12),

      // Affiche le titre de création de compte dans la langue sélectionnée.
      Text(
        AppLocalizations.of(context)!.createAccount,

        // Centre le texte horizontalement.
        textAlign: TextAlign.center,

        // Définit l'apparence du titre.
        style: const TextStyle(
          color: AppColors.navy,
          fontSize: 28,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );
}
