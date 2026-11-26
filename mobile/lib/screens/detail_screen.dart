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

  Future<void> _delete(BuildContext context, Contact contact) async {
    final strings = AppLocalizations.of(context)!;
    final model = context.read<ContactsModel>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (!await confirmDeleteContact(context, contact)) return;
    try {
      await model.supprimer(contact.id!);
      navigator.pop();
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(strings.messageFor(error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final initial = ModalRoute.of(context)!.settings.arguments as Contact;
    // Relit le contact dans le modèle pour afficher les modifications.
    final contact = context.watch<ContactsModel>().parId(initial.id) ?? initial;

    return Scaffold(
      appBar: AppBar(title: Text(strings.detail)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ContactDetailHeader(contact: contact),
                const SizedBox(height: 32),
                ContactDetailActions(
                  onEdit: () => Navigator.pushNamed(
                    context,
                    RouteNames.addContact,
                    arguments: contact,
                  ),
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
