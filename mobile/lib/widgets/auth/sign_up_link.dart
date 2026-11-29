import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../routes/route_names.dart';
import '../../theme/app_theme.dart';

/// Lien « Pas de compte ? » de l'écran de connexion, vers l'inscription.
class SignUpLink extends StatelessWidget {
  const SignUpLink({super.key});

  @override
  Widget build(BuildContext context) => TextButton(
    // Navigue vers l'écran d'inscription en utilisant son nom de route.
    onPressed: () => Navigator.of(context).pushNamed(RouteNames.signUp),

    // Texte affiché dans le bouton.
    child: Text(
      // Récupère le texte traduit selon la langue sélectionnée.
      AppLocalizations.of(context)!.noAccount,

      // Centre le texte horizontalement.
      textAlign: TextAlign.center,

      // Définit l'apparence du lien.
      style: const TextStyle(
        color: AppColors.text,
        fontWeight: FontWeight.w700,
        fontSize: 15,
      ),
    ),
  );
}
