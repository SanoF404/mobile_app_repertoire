import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/contact.dart';
import '../../providers/contacts_model.dart';
import '../../routes/route_names.dart';
import '../common/show_error_snack_bar.dart';
import '../contact_card.dart';
import '../dialogs/confirm_delete_dialog.dart';
import 'swipe_delete_background.dart';

/// Liste des contacts : toucher ouvre le détail, glisser supprime (avec
/// confirmation).
class ContactsListView extends StatelessWidget {
  const ContactsListView({super.key, required this.contacts});

  final List<Contact> contacts;

  Future<void> _delete(BuildContext context, Contact contact) async {
    try {
      await context.read<ContactsModel>().supprimer(contact.id!);
    } catch (error) {
      if (context.mounted) showErrorSnackBar(context, error);
    }
  }

  @override
  Widget build(BuildContext context) => ListView.builder(
    itemCount: contacts.length,
    itemBuilder: (_, index) {
      final contact = contacts[index];
      return Dismissible(
        key: ValueKey(contact.id),
        direction: DismissDirection.endToStart,
        background: const SwipeDeleteBackground(),
        confirmDismiss: (_) => confirmDeleteContact(context, contact),
        onDismissed: (_) => _delete(context, contact),
        child: ContactCard(
          contact: contact,
          onTap: () => Navigator.pushNamed(
            context,
            RouteNames.detail,
            arguments: contact,
          ),
        ),
      );
    },
  );
}
