import 'package:flutter/material.dart';

/// Fond rouge avec corbeille révélé quand on glisse un contact pour le supprimer.
class SwipeDeleteBackground extends StatelessWidget {
  const SwipeDeleteBackground({super.key});

  @override
  Widget build(BuildContext context) => Container(
    color: Colors.red,
    alignment: AlignmentDirectional.centerEnd,
    padding: const EdgeInsetsDirectional.only(end: 20),
    child: const Icon(Icons.delete, color: Colors.white),
  );
}
