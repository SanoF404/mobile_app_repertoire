import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../l10n/error_messages.dart';
import '../models/contact.dart';
import '../providers/contacts_model.dart';
import '../routes/route_names.dart';
import '../widgets/detail/contact_detail_actions.dart';
import '../widgets/detail/contact_detail_header.dart';
import '../widgets/dialogs/confirm_delete_dialog.dart';

/// Détail d'un contact, avec modification et suppression.
/// Le Contact arrive en argument de route (voir ContactsListView).
class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key});

  // Gère la suppression du contact sélectionné.
  Future<void> _delete(BuildContext context, Contact contact) async {
    // Récupère les textes traduits.
    final strings = AppLocalizations.of(context)!;

    // Récupère le modèle des contacts depuis Provider.
    final model = context.read<ContactsModel>();

    // Récupère le navigateur pour revenir à l'écran précédent.
    final navigator = Navigator.of(context);

    // Récupère le gestionnaire des messages temporaires.
    final messenger = ScaffoldMessenger.of(context);

    // Demande une confirmation avant de supprimer le contact.
    // Si l'utilisateur annule, la fonction s'arrête immédiatement.
    if (!await confirmDeleteContact(context, contact)) return;

    try {
      // Demande au modèle de supprimer le contact à partir de son identifiant.
      await model.supprimer(contact.id!);

      // Revient à l'écran précédent après une suppression réussie.
      navigator.pop();
    } catch (error) {
      // En cas d'erreur, affiche un message traduit dans un SnackBar.
      messenger.showSnackBar(
        SnackBar(content: Text(strings.messageFor(error))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Récupère les textes traduits.
    final strings = AppLocalizations.of(context)!;

    // Récupère le contact transmis lors de l'ouverture de la route.
    final initial = ModalRoute.of(context)!.settings.arguments as Contact;

    // Écoute les changements du modèle et recherche la version actuelle
    // du contact. Si elle n'est pas trouvée, conserve le contact initial.
    final contact = context.watch<ContactsModel>().parId(initial.id) ?? initial;

    return Scaffold(
      // Barre supérieure avec le titre de l'écran.
      appBar: AppBar(title: Text(strings.detail)),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            // Définit une marge intérieure de 24 pixels logiques.
            padding: const EdgeInsets.all(24),

            // Organise verticalement les informations et les actions.
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Affiche l'avatar, le nom complet et le téléphone.
                ContactDetailHeader(contact: contact),

                const SizedBox(height: 32),

                // Affiche les boutons Modifier et Supprimer.
                ContactDetailActions(
                  // Ouvre le formulaire d'ajout en lui transmettant le contact.
                  // Ce même formulaire peut ainsi être utilisé pour modifier.
                  onEdit: () => Navigator.pushNamed(
                    context,
                    RouteNames.addContact,
                    arguments: contact,
                  ),

                  // Déclenche le processus de suppression avec confirmation.
                  onDelete: () => _delete(context, contact),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
