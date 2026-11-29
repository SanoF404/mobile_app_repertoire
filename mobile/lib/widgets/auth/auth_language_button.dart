// Importe les widgets et composants graphiques de Flutter.
import 'package:flutter/material.dart';

// Permet d'accéder aux données et modèles partagés avec Provider.
import 'package:provider/provider.dart';

// Importe le système de traduction de l'application.
import '../../l10n/app_localizations.dart';

// Importe le modèle responsable du changement de langue.
import '../../providers/locale_model.dart';

// Importe les couleurs et les styles personnalisés.
import '../../theme/app_theme.dart';

/// Bouton de langue (français / arabe) en haut de l'écran de connexion.
class AuthLanguageButton extends StatelessWidget {
  // Constructeur du widget.
  const AuthLanguageButton({super.key});

  // Construit le bouton de changement de langue.
  @override
  Widget build(BuildContext context) => Align(
    // Positionne le bouton à la fin de la direction de lecture.
    // À droite en français et à gauche en arabe.
    alignment: AlignmentDirectional.centerEnd,

    child: IconButton(
      // Texte descriptif affiché lorsque l'utilisateur survole le bouton.
      // Il est également utile pour l'accessibilité.
      tooltip: AppLocalizations.of(context)!.language,

      // Récupère LocaleModel avec Provider et appelle sa méthode toggle().
      // Cette méthode inverse la langue actuelle et notifie les widgets.
      onPressed: context.read<LocaleModel>().toggle,

      // Icône représentant le changement de langue.
      // Utilise la couleur principale définie dans AppColors.
      icon: const Icon(Icons.language, color: AppColors.navy),
    ),
  );
}
