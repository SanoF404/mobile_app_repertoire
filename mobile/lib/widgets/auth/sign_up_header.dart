import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';

/// Icône et titre en haut de l'écran de création de compte.
class SignUpHeader extends StatelessWidget {
  const SignUpHeader({super.key});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(
        Icons.person_add_alt_1_rounded,
        size: 58,
        color: AppColors.navy,
      ),
      const SizedBox(height: 12),
      Text(
        AppLocalizations.of(context)!.createAccount,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.navy,
          fontSize: 28,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );
}
