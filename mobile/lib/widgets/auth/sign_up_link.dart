import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../routes/route_names.dart';
import '../../theme/app_theme.dart';

/// Lien « Pas de compte ? » de l'écran de connexion, vers l'inscription.
class SignUpLink extends StatelessWidget {
  const SignUpLink({super.key});

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => Navigator.of(context).pushNamed(RouteNames.signUp),
    child: Text(
      AppLocalizations.of(context)!.noAccount,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: AppColors.text,
        fontWeight: FontWeight.w700,
        fontSize: 15,
      ),
    ),
  );
}
