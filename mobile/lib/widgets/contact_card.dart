import 'package:flutter/material.dart';

import '../models/contact.dart';
import 'contact_avatar.dart';

/// Une ligne de la liste : initiale, nom complet et téléphone.
class ContactCard extends StatelessWidget {
  const ContactCard({super.key, required this.contact, this.onTap});

  final Contact contact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    // Lu par les lecteurs d'écran : "Sami Trabelsi, 98123456".
    label: '${contact.nomComplet}, ${contact.telephone}',
    button: onTap != null,
    excludeSemantics: true,
    child: ListTile(
      leading: ContactAvatar(contact: contact),
      title: Text(contact.nomComplet),
      subtitle: Text(contact.telephone, textDirection: TextDirection.ltr),
      onTap: onTap,
    ),
  );
}
