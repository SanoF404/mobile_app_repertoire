import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../routes/route_names.dart';

/// Lien « Déjà un compte ? » de l'écran d'inscription, vers la connexion.
class LoginLink extends StatelessWidget {
  const LoginLink({super.key});

  @override
  Widget build(BuildContext context) => TextButton(
    // Remplace l'écran actuel par l'écran de connexion.
    onPressed: () =>
        Navigator.of(context).pushReplacementNamed(RouteNames.login),

    // Affiche le texte traduit selon la langue sélectionnée.
    child: Text(AppLocalizations.of(context)!.haveAccount),
  );
}
