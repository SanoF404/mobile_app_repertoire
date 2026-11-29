// Importe les widgets et composants graphiques de Flutter.
import 'package:flutter/material.dart';

/// Fond rouge avec une corbeille révélé quand on glisse un contact
/// vers la gauche pour le supprimer.
class SwipeDeleteBackground extends StatelessWidget {
  // Constructeur du widget.
  const SwipeDeleteBackground({super.key});

  // Construit le fond affiché pendant le glissement.
  @override
  Widget build(BuildContext context) => Container(
    // Définit la couleur rouge du fond.
    color: Colors.red,

    // Positionne le contenu à la fin de la direction de lecture.
    // Dans une interface LTR, cela correspond au côté droit.
    // Dans une interface RTL, cela correspond au côté gauche.
    alignment: AlignmentDirectional.centerEnd,

    // Ajoute un espace intérieur de 20 pixels du côté de la fin.
    padding: const EdgeInsetsDirectional.only(end: 20),

    // Affiche une icône de corbeille blanche.
    child: const Icon(Icons.delete, color: Colors.white),
  );
}
