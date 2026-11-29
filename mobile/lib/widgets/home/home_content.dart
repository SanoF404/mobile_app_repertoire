// Importe les composants de base de Flutter.
import 'package:flutter/material.dart';

// Importe le modèle représentant un contact.
import '../../models/contact.dart';

// Importe le gestionnaire central des contacts.
import '../../providers/contacts_model.dart';

// Importe les widgets correspondant aux différents états de l'écran.
import 'contacts_empty_state.dart';
import 'contacts_error_state.dart';
import 'contacts_list_view.dart';

/// Corps de l'écran principal.
///
/// Choisit entre les différents états :
— chargement ;
/// - erreur ;
/// - liste vide ;
/// - liste de contacts.
class HomeContent extends StatelessWidget {
  /// Constructeur avec les paramètres obligatoires.
  const HomeContent({
    super.key,
    required this.model,
    required this.contacts,
    required this.isSearching,
    required this.isLoading,
    required this.loadingMore,
    required this.hasMore,
    required this.onLoadMore,
  });

  /// Gestionnaire central des contacts.
  /// Il permet notamment d'accéder aux erreurs et de relancer le chargement.
  final ContactsModel model;

  /// Liste des contacts déjà filtrés par la recherche.
  final List<Contact> contacts;

  /// Indique si l'utilisateur effectue une recherche.
  final bool isSearching;

  /// Indique si le chargement initial est en cours.
  final bool isLoading;

  /// Indique si une page supplémentaire est en cours de chargement.
  final bool loadingMore;

  /// Indique s'il reste des contacts à récupérer.
  final bool hasMore;

  /// Fonction appelée pour demander le chargement de la page suivante.
  final VoidCallback onLoadMore;

  /// Construit le contenu en fonction de l'état actuel.
  @override
  Widget build(BuildContext context) {
    // État 1 : chargement.
    // Affiche un indicateur si le chargement est actif
    // et qu'aucun contact n'est disponible à afficher.
    if (isLoading && contacts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // État 2 : erreur sans aucun contact à afficher.
    // Transmet l'erreur au widget spécialisé et permet de réessayer.
    if (model.error != null && model.items.isEmpty) {
      return ContactsErrorState(
        error: model.error!,
        onRetry: model.charger,
      );
    }

    // État 3 : liste vide ou recherche sans résultat.
    // Le widget reçoit isSearching pour adapter son message.
    if (contacts.isEmpty) {
      return ContactsEmptyState(isSearching: isSearching);
    }

    // Si aucun des états précédents ne s'applique,
    // affiche la liste des contacts et les paramètres de pagination.
    return ContactsListView(
      contacts: contacts,
      loadingMore: loadingMore,
      hasMore: hasMore,
      onLoadMore: onLoadMore,
    );
  }
}