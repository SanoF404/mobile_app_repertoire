import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/contacts_model.dart';
import '../../providers/locale_model.dart';

/// Barre du haut de l'écran principal : actualiser, langue, déconnexion.
class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({
    super.key,
    required this.canLogout,
    required this.onLogout,
  });

  /// Faux en mode SQLite local, où il n'y a pas de compte.
  final bool canLogout;
  final VoidCallback onLogout;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final model = context.watch<ContactsModel>();
    return AppBar(
      title: Text(strings.appTitle),
      actions: [
        IconButton(
          tooltip: strings.retry,
          onPressed: model.loading ? null : model.charger,
          icon: const Icon(Icons.refresh),
        ),
        IconButton(
          tooltip: strings.language,
          onPressed: context.read<LocaleModel>().toggle,
          icon: const Icon(Icons.language),
        ),
        if (canLogout)
          IconButton(
            tooltip: strings.logout,
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
          ),
      ],
    );
  }
}
