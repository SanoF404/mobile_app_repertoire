import 'package:flutter/material.dart';

/// Palette de couleurs partagée par les écrans et les composants.
abstract final class AppColors {
  // Couleur principale de l'arrière-plan.
  static const background = Color(0xFFEAECF1);

  // Couleur principale utilisée notamment pour les éléments de navigation.
  static const navy = Color.fromARGB(255, 103, 32, 104);

  // Couleur destinée au texte.
  static const text = Color(0xFF17283F);
}

/// Thème général utilisé par MaterialApp.
abstract final class AppTheme {
  // Fournit le thème clair de l'application.
  static ThemeData get light => ThemeData(
    // Active Material Design 3.
    useMaterial3: true,

    // Génère une palette de couleurs à partir de la couleur principale.
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.navy),

    // Définit la couleur d'arrière-plan des Scaffold.
    scaffoldBackgroundColor: AppColors.background,

    // Définit la police utilisée par défaut.
    fontFamily: 'Roboto',

    // Personnalise l'apparence des barres supérieures.
    appBarTheme: const AppBarTheme(
      // Couleur de fond de l'AppBar.
      backgroundColor: AppColors.background,

      // Couleur du titre et des icônes.
      foregroundColor: AppColors.navy,

      // Supprime l'ombre classique sous la barre.
      elevation: 0,

      // Empêche l'apparition d'une ombre supplémentaire lors du défilement.
      scrolledUnderElevation: 0,
    ),
  );
}

/// Crée l'effet de relief doux utilisé pour les champs et les boutons.
/// Le paramètre pressed permet de choisir les ombres de l'état enfoncé.
BoxDecoration neumorphicDecoration({
  // Rayon des coins arrondis.
  double radius = 28,

  // Indique si le composant est dans son état enfoncé.
  bool pressed = false,
}) {
  return BoxDecoration(
    // Utilise la couleur de fond de l'application.
    color: AppColors.background,

    // Arrondit les coins du composant.
    borderRadius: BorderRadius.circular(radius),

    // Définit les ombres selon l'état du composant.
    boxShadow: pressed
        ? const [
            // Ombre inférieure et droite, plus rapprochée.
            BoxShadow(
              color: Color(0xFFD1D4DC),
              offset: Offset(5, 5),
              blurRadius: 10,
            ),

            // Ombre supérieure et gauche.
            BoxShadow(
              color: Colors.white,
              offset: Offset(-5, -5),
              blurRadius: 10,
            ),
          ]
        : const [
            // Ombre inférieure et droite pour l'état normal.
            BoxShadow(
              color: Color(0xFFD0D3DC),
              offset: Offset(7, 7),
              blurRadius: 14,
            ),

            // Ombre supérieure et gauche pour créer un effet de relief.
            BoxShadow(
              color: Colors.white,
              offset: Offset(-7, -7),
              blurRadius: 14,
            ),
          ],
  );
}
