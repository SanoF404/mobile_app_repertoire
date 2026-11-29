import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Illustration décorative montrant un répertoire relié à des contacts.
class DirectoryIllustration extends StatelessWidget {
  const DirectoryIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    // Le Stack permet de superposer et de positionner les éléments de l'illustration.
    return SizedBox(
      height: 235,
      width: double.infinity,
      child: Stack(
        // Place les éléments au centre par défaut, sauf ceux positionnés explicitement.
        alignment: Alignment.center,
        children: [
          // Premier contact : positionné en haut à gauche.
          Positioned(
            left: 12,
            top: 35,
            child: _contactCard(color: const Color(0xFF7389AE), size: 64),
          ),
          // Deuxième contact : positionné en haut à droite.
          Positioned(
            right: 12,
            top: 35,
            child: _contactCard(color: const Color(0xFF8799B7), size: 64),
          ),
          // Troisième contact : positionné en bas à gauche.
          Positioned(
            left: 72,
            bottom: 17,
            child: _contactCard(color: const Color(0xFF526F9D), size: 75),
          ),
          // Quatrième contact : positionné en bas à droite.
          Positioned(
            right: 72,
            bottom: 17,
            child: _contactCard(color: const Color(0xFF526F9D), size: 75),
          ),
          // Cercle central représentant le répertoire de contacts.
          Container(
            width: 102,
            height: 102,
            decoration: const BoxDecoration(
              color: AppColors.background,
              shape: BoxShape.circle,
              boxShadow: [
                // Ombre en bas à droite pour créer un effet de relief.
                BoxShadow(
                  color: Color(0xFFD0D3DC),
                  offset: Offset(6, 6),
                  blurRadius: 13,
                ),
                // Ombre claire en haut à gauche pour renforcer l'effet de relief.
                BoxShadow(
                  color: Colors.white,
                  offset: Offset(-6, -6),
                  blurRadius: 13,
                ),
              ],
            ),
            // Icône principale du répertoire.
            child: const Icon(
              Icons.contacts_rounded,
              color: AppColors.navy,
              size: 53,
            ),
          ),
          // Ligne inférieure composée de deux traits et d'une icône de téléphone.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _connectionLine(),
                const SizedBox(width: 8),
                const Icon(
                  Icons.phone_in_talk_rounded,
                  size: 21,
                  color: AppColors.navy,
                ),
                const SizedBox(width: 8),
                _connectionLine(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Construit un contact circulaire avec une icône de personne.
  // La couleur et la taille sont définies par les paramètres reçus.
  Widget _contactCard({required Color color, required double size}) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.background,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Color(0xFFD2D5DD),
            offset: Offset(4, 4),
            blurRadius: 9,
          ),
          BoxShadow(color: Colors.white, offset: Offset(-4, -4), blurRadius: 9),
        ],
      ),
      // L'icône occupe 55 % de la taille du cercle.
      child: Icon(Icons.person_rounded, size: size * 0.55, color: color),
    );
  }

  // Construit un petit trait horizontal décoratif.
  Widget _connectionLine() {
    return Container(width: 48, height: 2, color: const Color(0xFF9AA8BF));
  }
}
