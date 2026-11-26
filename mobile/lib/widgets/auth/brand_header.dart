import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Logo rond et nom PEOPLEO affichés en haut de l'écran de connexion.
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: neumorphicDecoration(radius: 50),
          child: const Icon(
            Icons.people_alt_rounded,
            size: 43,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(width: 18),
        const Text(
          'PEOPLEO',
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w300,
            letterSpacing: 2.5,
            color: AppColors.text,
          ),
        ),
      ],
    ),
  );
}
