import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Bouton principal de l'écran de connexion (relief doux, indicateur de
/// chargement pendant la requête).
class NeumorphicSubmitButton extends StatelessWidget {
  const NeumorphicSubmitButton({
    super.key,
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  // Texte affiché sur le bouton lorsque le chargement est terminé.
  final String label;

  // Indique si une opération est actuellement en cours.
  final bool isLoading;

  // Fonction exécutée lorsque l'utilisateur appuie sur le bouton.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Container(
    // Définit la largeur du bouton.
    width: 230,

    // Définit une hauteur minimale de 58 pixels logiques.
    constraints: const BoxConstraints(minHeight: 58),

    // Applique la décoration avec effet de relief définie dans app_theme.dart.
    decoration: neumorphicDecoration(radius: 35),

    child: Material(
      // Rend la surface Material transparente pour conserver la décoration du Container.
      color: Colors.transparent,
      child: InkWell(
        // Arrondit la zone interactive pour correspondre à la forme du bouton.
        borderRadius: BorderRadius.circular(35),

        // Désactive l'action pendant le chargement.
        // Sinon, exécute la fonction transmise par le widget parent.
        onTap: isLoading ? null : onPressed,

        child: Center(
          // Affiche un indicateur de chargement ou le texte du bouton.
          child: isLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.navy,
                  ),
                )
              : Text(
                  label,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: AppColors.text,
                  ),
                ),
        ),
      ),
    ),
  );
}
