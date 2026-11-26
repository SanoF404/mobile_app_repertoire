import 'package:flutter/material.dart';

import '../../models/contact.dart';
import '../contact_avatar.dart';

/// En-tête de l'écran de détail : grande pastille, nom complet, téléphone.
class ContactDetailHeader extends StatelessWidget {
  const ContactDetailHeader({super.key, required this.contact});

  final Contact contact;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ContactAvatar(contact: contact, radius: 48, fontSize: 36),
      const SizedBox(height: 16),
      Text(
        contact.nomComplet,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: 8),
      Text(
        contact.telephone,
        textDirection: TextDirection.ltr,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    ],
  );
}
