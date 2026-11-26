import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/locale_model.dart';
import '../../theme/app_theme.dart';

/// Bouton de langue (français / arabe) en haut de l'écran de connexion.
class AuthLanguageButton extends StatelessWidget {
  const AuthLanguageButton({super.key});

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: IconButton(
      tooltip: AppLocalizations.of(context)!.language,
      onPressed: context.read<LocaleModel>().toggle,
      icon: const Icon(Icons.language, color: AppColors.navy),
    ),
  );
}
