import 'package:flutter/material.dart';

import '../../models/contact.dart';
import '../../providers/contacts_model.dart';
import 'contacts_empty_state.dart';
import 'contacts_error_state.dart';
import 'contacts_list_view.dart';

/// Corps de l'écran principal : choisit entre les trois états
/// (chargement, erreur, liste vide) ou la liste.
class HomeContent extends StatelessWidget {
  const HomeContent({
    super.key,
    required this.model,
    required this.contacts,
    required this.isSearching,
  });

  final ContactsModel model;

  /// Contacts déjà filtrés par la recherche.
  final List<Contact> contacts;
  final bool isSearching;

  @override
  Widget build(BuildContext context) {
    // État 1 : chargement.
    if (model.loading && model.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    // État 2 : erreur sans rien à afficher.
    if (model.error != null && model.items.isEmpty) {
      return ContactsErrorState(error: model.error!, onRetry: model.charger);
    }
    // État 3 : liste vide (ou recherche sans résultat).
    if (contacts.isEmpty) {
      return ContactsEmptyState(isSearching: isSearching);
    }
    return ContactsListView(contacts: contacts);
  }
}
