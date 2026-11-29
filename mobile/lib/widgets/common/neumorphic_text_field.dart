// Importe les widgets et composants graphiques de Flutter.
import 'package:flutter/material.dart';

// Importe les couleurs et les décorations personnalisées du thème.
import '../../theme/app_theme.dart';

/// Champ de saisie au relief doux, partagé par la connexion et l'inscription.
/// Si [onToggleVisibility] est fourni, un œil permet d'afficher le texte.
class NeumorphicTextField extends StatelessWidget {
  // Constructeur avec les paramètres nécessaires à la configuration du champ.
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

  /// Contrôleur permettant de lire et de modifier le texte saisi.
  final TextEditingController controller;

  /// Texte indicatif affiché lorsque le champ est vide.
  final String hintText;

  /// Icône affichée à gauche du champ.
  final IconData icon;

  /// Type de clavier à afficher : texte, e-mail, téléphone, etc.
  /// Peut rester null pour utiliser le clavier par défaut.
  final TextInputType? keyboardType;

  /// Définit la transformation des caractères saisis
  /// (aucune transformation, majuscules, mots, phrases...).
  final TextCapitalization textCapitalization;

  /// Indique si le texte doit être masqué, notamment pour un mot de passe.
  final bool obscureText;

  /// Force la saisie de gauche à droite (e-mail, mot de passe)
  /// même lorsque l'interface est en arabe.
  final bool ltr;

  /// Fonction facultative appelée lorsque l'utilisateur appuie sur l'œil.
  final VoidCallback? onToggleVisibility;

  // Construit le champ de saisie personnalisé.
  @override
  Widget build(BuildContext context) => Container(
    // Définit une hauteur minimale de 62 pixels.
    constraints: const BoxConstraints(minHeight: 62),

    // Applique la décoration neumorphique définie dans app_theme.dart.
    decoration: neumorphicDecoration(radius: 30),

    // Champ de saisie interactif.
    child: TextField(
      // Associe le contrôleur au champ pour gérer son contenu.
      controller: controller,

      // Définit le type de clavier à afficher.
      keyboardType: keyboardType,

      // Définit la capitalisation du texte saisi.
      textCapitalization: textCapitalization,

      // Masque ou affiche le texte selon la valeur de obscureText.
      obscureText: obscureText,

      // Si ltr est true, impose une direction gauche-droite.
      // Sinon, Flutter utilise la direction déterminée par le contexte.
      textDirection: ltr ? TextDirection.ltr : null,

      // Définit la couleur du texte saisi.
      style: const TextStyle(color: AppColors.text),

      // Personnalise l'apparence intérieure du champ.
      decoration: InputDecoration(
        // Texte indicatif visible lorsque le champ est vide.
        hintText: hintText,

        // Couleur du texte indicatif.
        hintStyle: const TextStyle(color: Color(0xFF9AA1AF)),

        // Icône placée avant le texte saisi.
        prefixIcon: Icon(icon, color: AppColors.navy),

        // Affiche un bouton à droite uniquement si une fonction
        // de changement de visibilité a été fournie.
        suffixIcon: onToggleVisibility == null
            ? null
            : IconButton(
                // Appelle la fonction fournie par le composant parent.
                onPressed: onToggleVisibility,

                // Change l'icône selon l'état de visibilité du texte.
                icon: Icon(
                  obscureText
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.navy,
                ),
              ),

        // Supprime la bordure standard du TextField.
        border: InputBorder.none,

        // Définit l'espacement vertical intérieur du champ.
        contentPadding: const EdgeInsets.symmetric(vertical: 19),
      ),
    ),
  );
}
