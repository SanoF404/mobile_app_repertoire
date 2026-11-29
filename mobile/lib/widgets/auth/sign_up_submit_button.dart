import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';

/// Bouton « Créer un compte » pleine largeur, avec indicateur de chargement.
class SignUpSubmitButton extends StatelessWidget {
  const SignUpSubmitButton({
    super.key,
    required this.isLoading,
    required this.onPressed,
  });

  // Indique si la création du compte est en cours.
  final bool isLoading;

  // Fonction exécutée lorsque l'utilisateur appuie sur le bouton.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    // Occupe toute la largeur disponible dans le parent.
    width: double.infinity,
    child: ElevatedButton(
      // Désactive le bouton pendant le chargement.
      // Sinon, exécute la fonction transmise par le parent.
      onPressed: isLoading ? null : onPressed,

      // Personnalise l'apparence du bouton.
      style: ElevatedButton.styleFrom(
        // Définit une hauteur minimale de 56 pixels logiques.
        minimumSize: const Size.fromHeight(56),

        // Définit la couleur de fond.
        backgroundColor: AppColors.navy,

        // Définit la couleur du texte et des éléments au premier plan.
        foregroundColor: Colors.white,

        // Donne au bouton une forme rectangulaire avec des coins arrondis.
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),

      // Affiche un indicateur de chargement ou le texte du bouton.
      child: isLoading
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Text(AppLocalizations.of(context)!.createAccount),
    ),
  );
}
