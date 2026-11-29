// Importe Timer pour gérer le délai avant de lancer une recherche.
import 'dart:async';

// Importe les composants de l'interface Flutter.
import 'package:flutter/material.dart';

// Importe Provider pour accéder à ContactsModel et observer ses changements.
import 'package:provider/provider.dart';

// Importe les traductions de l'application.
import '../l10n/app_localizations.dart';

// Importe le modèle Contact.
import '../models/contact.dart';

// Importe le gestionnaire central des contacts.
import '../providers/contacts_model.dart';

// Importe les noms des routes de navigation.
import '../routes/route_names.dart';

// Importe le service responsable de l'authentification.
import '../services/auth_service.dart';

// Importe les widgets spécialisés de l'écran principal.
import '../widgets/home/add_contact_button.dart';
import '../widgets/home/contact_count_label.dart';
import '../widgets/home/contact_search_field.dart';
import '../widgets/home/contacts_error_banner.dart';
import '../widgets/home/home_app_bar.dart';
import '../widgets/home/home_content.dart';

/// Écran principal : recherche, liste, suppression par glissement.
///
/// Il conserve uniquement l'état de la recherche.
/// L'affichage est délégué aux widgets de lib/widgets/home.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.canLogout = true});

  /// Indique si la déconnexion est autorisée.
  ///
  /// Faux en mode SQLite local, où il n'y a pas de compte utilisateur.
  final bool canLogout;

  /// Crée l'état associé à cet écran.
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

/// Contient l'état et les comportements de l'écran principal.
class _HomeScreenState extends State<HomeScreen> {
  /// Contrôleur permettant de lire et gérer le texte du champ de recherche.
  final _search = TextEditingController();

  /// Timer utilisé pour attendre avant de lancer une recherche.
  Timer? _searchDebounce;

  /// Méthode appelée lors de la création de l'écran.
  @override
  void initState() {
    super.initState();

    // Attend la fin de la première construction de l'interface
    // avant de charger les contacts.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Vérifie que l'écran existe toujours avant d'utiliser son contexte.
      if (mounted) context.read<ContactsModel>().charger();
    });
  }

  /// Libère les ressources lorsque l'écran est détruit.
  @override
  void dispose() {
    // Annule une recherche programmée qui n'a pas encore été exécutée.
    _searchDebounce?.cancel();

    // Libère le contrôleur du champ de recherche.
    _search.dispose();

    super.dispose();
  }

  /// Méthode appelée à chaque modification du texte de recherche.
  void _onSearchChanged(String value) {
    // Reconstruit l'interface pour actualiser les éléments liés à la recherche.
    setState(() {});

    // Annule le précédent Timer pour éviter de lancer trop de recherches.
    _searchDebounce?.cancel();

    // Attend 250 millisecondes avant de lancer la recherche.
    // Si l'utilisateur continue à écrire, le Timer sera annulé.
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      // Vérifie que l'écran existe toujours avant de lancer le chargement.
      if (mounted) context.read<ContactsModel>().charger(query: value);
    });
  }

  /// Gère la déconnexion de l'utilisateur.
  Future<void> _logout() async {
    // Récupère ContactsModel sans écouter ses changements.
    final model = context.read<ContactsModel>();

    // Récupère le gestionnaire de navigation.
    final navigator = Navigator.of(context);

    // Récupère le gestionnaire des messages temporaires.
    final messenger = ScaffoldMessenger.of(context);

    // Récupère les textes traduits dans la langue actuelle.
    final strings = AppLocalizations.of(context)!;

    // Indique si le serveur a confirmé la déconnexion.
    var serverConfirmed = false;

    try {
      // Demande au service d'authentification de déconnecter l'utilisateur.
      // revokeRemote dépend de la configuration de l'écran.
      serverConfirmed = await AuthService.logout(
        revokeRemote: widget.canLogout,
      );
    } catch (_) {
      // Même si la déconnexion distante échoue,
      // le nettoyage local et le retour à l'écran de connexion continuent.
    } finally {
      // Vide les contacts conservés en mémoire.
      model.vider();

      // Retourne à l'écran de connexion en supprimant
      // les anciennes routes de la pile de navigation.
      navigator.pushNamedAndRemoveUntil(RouteNames.login, (_) => false);
    }

    // Affiche un avertissement si le serveur n'a pas confirmé
    // la déconnexion alors qu'une déconnexion distante était demandée.
    if (widget.canLogout && !serverConfirmed) {
      messenger.showSnackBar(
        SnackBar(content: Text(strings.logoutServerNotConfirmed)),
      );
    }
  }

  /// Construit l'interface de l'écran principal.
  @override
  Widget build(BuildContext context) {
    // Observe ContactsModel : l'écran sera reconstruit
    // lorsque ce modèle appellera notifyListeners().
    final model = context.watch<ContactsModel>();

    // Récupère le texte de recherche en supprimant les espaces extérieurs.
    final query = _search.text.trim();

    // Vérifie si les données chargées correspondent
    // au texte actuellement présent dans le champ de recherche.
    final matchesQuery = model.loadedQuery == query;

    // Affiche les contacts uniquement si les résultats
    // correspondent à la recherche actuelle.
    final List<Contact> contacts = matchesQuery ? model.items : const [];

    // Structure générale de l'écran.
    return Scaffold(
      // Barre supérieure avec le titre et l'action de déconnexion.
      appBar: HomeAppBar(canLogout: widget.canLogout, onLogout: _logout),

      // Bouton flottant permettant d'ajouter un contact.
      floatingActionButton: const AddContactButton(),

      // Contenu principal organisé verticalement.
      body: Column(
        children: [
          // Champ de recherche associé à son contrôleur et à son événement.
          ContactSearchField(controller: _search, onChanged: _onSearchChanged),

          // Affiche le nombre total de résultats
          // uniquement si la recherche correspond aux données chargées.
          if (matchesQuery && model.totalCount > 0)
            ContactCountLabel(count: model.totalCount),

          // Affiche une barre de progression pendant le chargement
          // ou lorsque les résultats affichés ne correspondent plus
          // à la recherche actuellement saisie.
          if ((model.loading || !matchesQuery) && model.items.isNotEmpty)
            const LinearProgressIndicator(),

          // Affiche un message d'erreur si des contacts sont déjà présents.
          if (model.error != null && model.items.isNotEmpty)
            ContactsErrorBanner(
              error: model.error!,

              // Si le chargement de la page suivante a échoué,
              // le bouton de nouvelle tentative relance cette page.
              // Sinon, il relance le chargement de la recherche actuelle.
              onRetry: model.errorOnNextPage
                  ? model.chargerSuivant
                  : () => model.charger(query: model.query),
            ),

          // Occupe tout l'espace vertical restant.
          Expanded(
            // Délègue l'affichage de la liste et des différents états
            // au widget HomeContent.
            child: HomeContent(
              model: model,
              contacts: contacts,

              // Indique si un texte de recherche est présent.
              isSearching: _search.text.isNotEmpty,

              // Indique si les contacts sont en cours de chargement
              // ou si les résultats ne correspondent pas encore à la recherche.
              isLoading: model.loading || !matchesQuery,

              // Transmet l'état de chargement de la page suivante.
              loadingMore: model.loadingMore,

              // Autorise le chargement supplémentaire
              // uniquement lorsque les résultats sont à jour.
              hasMore: matchesQuery && model.hasMore,

              // Transmet la méthode de chargement de la page suivante.
              onLoadMore: model.chargerSuivant,
            ),
          ),
        ],
      ),
    );
  }
}
