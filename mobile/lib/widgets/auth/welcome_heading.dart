import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';

/// Titre « Bienvenue » et sous-titre de l'écran de connexion.
class WelcomeHeading extends StatelessWidget {
  const WelcomeHeading({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.welcome,
          style: const TextStyle(
            fontSize: 43,
            fontWeight: FontWeight.w800,
            color: AppColors.navy,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          strings.getStarted,
          style: const TextStyle(fontSize: 22, color: AppColors.text),
        ),
      ],
    );
  }
}
