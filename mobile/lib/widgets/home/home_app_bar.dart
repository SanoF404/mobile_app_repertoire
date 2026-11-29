import 'package:flutter/material.dart';

// Importe Provider pour accéder aux modèles de l'application.
import 'package:provider/provider.dart';

// Importe les traductions de l'application.
import '../../l10n/app_localizations.dart';

// Importe le gestionnaire des contacts.
import '../../providers/contacts_model.dart';

// Importe le gestionnaire de la langue.
import '../../providers/locale_model.dart';

/// Barre supérieure de l'écran principal : actualisation, langue et déconnexion.
class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  // Constructeur recevant l'autorisation de déconnexion
  // et la fonction à exécuter lors de cette action.
  const HomeAppBar({
    super.key,
    required this.canLogout,
    required this.onLogout,
  });

  /// Indique si la déconnexion est autorisée.
  /// Faux en mode SQLite local, où il n'y a pas de compte utilisateur.
  final bool canLogout;

  // Fonction de rappel exécutée lorsque l'utilisateur demande la déconnexion.
  final VoidCallback onLogout;

  // Indique la hauteur souhaitée pour la barre supérieure.
  // kToolbarHeight est la hauteur standard d'une AppBar Flutter.
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  /// Construit la barre supérieure.
  @override
  Widget build(BuildContext context) {
    // Récupère les textes traduits dans la langue actuelle.
    final strings = AppLocalizations.of(context)!;

    // Observe ContactsModel pour suivre notamment l'état de chargement.
    final model = context.watch<ContactsModel>();

    return AppBar(
      // Affiche le titre de l'application.
      title: Text(strings.appTitle),

      // Définit les boutons affichés à droite de la barre.
      actions: [
        // Bouton d'actualisation des contacts.
        IconButton(
          tooltip: strings.retry,

          // Désactive le bouton pendant un chargement.
          // Sinon, appelle la méthode charger du modèle.
          onPressed: model.loading ? null : model.charger,

          icon: const Icon(Icons.refresh),
        ),

        // Bouton de changement de langue.
        IconButton(
          tooltip: strings.language,

          // Récupère LocaleModel sans écouter ses changements
          // et appelle sa méthode toggle.
          onPressed: context.read<LocaleModel>().toggle,

          icon: const Icon(Icons.language),
        ),

        // Affiche le bouton de déconnexion uniquement
        // lorsque cette fonctionnalité est autorisée.
        if (canLogout)
          IconButton(
            tooltip: strings.logout,

            // Délègue la déconnexion au widget parent.
            onPressed: onLogout,

            icon: const Icon(Icons.logout),
          ),
      ],
    );
  }
}
