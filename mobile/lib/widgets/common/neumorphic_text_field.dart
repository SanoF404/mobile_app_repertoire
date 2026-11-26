import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Champ de saisie au relief doux, partagé par la connexion et l'inscription.
/// Si [onToggleVisibility] est fourni, un œil permet d'afficher le texte.
class NeumorphicTextField extends StatelessWidget {
  const NeumorphicTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.icon,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.ltr = false,
    this.onToggleVisibility,
  });

  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final bool obscureText;

  /// Force la saisie de gauche à droite (e-mail, mot de passe) même en arabe.
  final bool ltr;
  final VoidCallback? onToggleVisibility;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 62),
    decoration: neumorphicDecoration(radius: 30),
    child: TextField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      obscureText: obscureText,
      textDirection: ltr ? TextDirection.ltr : null,
      style: const TextStyle(color: AppColors.text),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: Color(0xFF9AA1AF)),
        prefixIcon: Icon(icon, color: AppColors.navy),
        suffixIcon: onToggleVisibility == null
            ? null
            : IconButton(
                onPressed: onToggleVisibility,
                icon: Icon(
                  obscureText
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.navy,
                ),
              ),
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(vertical: 19),
      ),
    ),
  );
}
