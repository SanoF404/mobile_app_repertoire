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

  final String label;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Container(
    width: 230,
    constraints: const BoxConstraints(minHeight: 58),
    decoration: neumorphicDecoration(radius: 35),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(35),
        onTap: isLoading ? null : onPressed,
        child: Center(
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
