// Importe les composants graphiques de Flutter.
import 'package:flutter/material.dart';

// Importe Provider pour accéder à ContactsModel.
import 'package:provider/provider.dart';

// Importe le modèle représentant un contact.
import '../../models/contact.dart';

// Importe le gestionnaire central des contacts.
import '../../providers/contacts_model.dart';

// Importe les noms des routes de navigation.
import '../../routes/route_names.dart';

// Importe la fonction permettant d'afficher une erreur dans un SnackBar.
import '../common/show_error_snack_bar.dart';

// Importe le widget qui représente visuellement un contact.
import '../contact_card.dart';

// Importe la boîte de dialogue de confirmation de suppression.
import '../dialogs/confirm_delete_dialog.dart';

// Importe le fond visuel affiché pendant le glissement de suppression.
import 'swipe_delete_background.dart';

/// Affiche la liste des contacts.
///
/// Toucher un contact ouvre sa fiche détaillée.
/// Glisser un contact vers la gauche permet de demander sa suppression,
/// après confirmation.
class ContactsListView extends StatelessWidget {
  /// Constructeur avec les paramètres obligatoires.
  const ContactsListView({
    super.key,
    required this.contacts,
    required this.loadingMore,
    required this.hasMore,
    required this.onLoadMore,
  });

  /// Liste des contacts à afficher.
  final List<Contact> contacts;

  /// Indique si une page supplémentaire est en cours de chargement.
  final bool loadingMore;

  /// Indique s'il reste des contacts à récupérer.
  final bool hasMore;

  /// Fonction appelée pour demander le chargement de la page suivante.
  final VoidCallback onLoadMore;

  /// Supprime un contact à partir de son identifiant.
  Future<void> _delete(BuildContext context, Contact contact) async {
    try {
      // Récupère ContactsModel sans écouter ses changements,
      // puis demande la suppression du contact.
      // contact.id! suppose que l'identifiant n'est pas null.
      await context.read<ContactsModel>().supprimer(contact.id!);
    } catch (error) {
      // Vérifie que le contexte existe encore avant d'afficher l'erreur.
      if (context.mounted) showErrorSnackBar(context, error);
    }
  }

  /// Construit la liste des contacts.
  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollNotification>(
        // Écoute les notifications produites pendant le défilement.
        onNotification: (notification) {
          // Déclenche le chargement suivant si :
          // - une autre page est disponible ;
          // - aucun chargement supplémentaire n'est en cours ;
          // - il reste moins de 300 pixels avant la fin de la liste.
          if (hasMore &&
              !loadingMore &&
              notification.metrics.extentAfter < 300) {
            onLoadMore();
          }

          // Retourne false pour laisser la notification
          // continuer sa propagation dans l'arbre des widgets.
          return false;
        },

        // Construit les éléments de la liste progressivement.
        child: ListView.builder(
          // Ajoute un élément supplémentaire pour l'indicateur
          // de chargement lorsque loadingMore est vrai.
          itemCount: contacts.length + (loadingMore ? 1 : 0),

          // Construit chaque élément à partir de son index.
          itemBuilder: (_, index) {
            // Si l'index dépasse le nombre de contacts,
            // affiche l'indicateur de chargement à la fin de la liste.
            if (index >= contacts.length) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            // Récupère le contact correspondant à l'index actuel.
            final contact = contacts[index];

            // Dismissible permet de supprimer visuellement un élément
            // en le faisant glisser dans la direction autorisée.
            return Dismissible(
              // Identifie chaque élément grâce à l'identifiant du contact.
              key: ValueKey(contact.id),

              // Autorise uniquement le glissement de droite à gauche.
              direction: DismissDirection.endToStart,

              // Affiche le fond personnalisé pendant le glissement.
              background: const SwipeDeleteBackground(),

              // Demande une confirmation avant de supprimer le contact.
              // La fonction retourne un Future<bool?>.
              confirmDismiss: (_) => confirmDeleteContact(context, contact),

              // Appelle la suppression lorsque le glissement est confirmé.
              onDismissed: (_) => _delete(context, contact),

              // Contenu visible de l'élément : la carte du contact.
              child: ContactCard(
                contact: contact,

                // Au toucher, ouvre l'écran de détail du contact.
                onTap: () => Navigator.pushNamed(
                  context,
                  RouteNames.detail,

                  // Transmet le contact à l'écran de détail
                  // à travers les arguments de navigation.
                  arguments: contact,
                ),
              ),
            );
          },
        ),
      );
}
