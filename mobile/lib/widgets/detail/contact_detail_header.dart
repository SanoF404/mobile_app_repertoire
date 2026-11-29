import 'package:flutter/material.dart';

import '../../models/contact.dart';
import '../contact_avatar.dart';

/// En-tête de l'écran de détail : grande pastille, nom complet, téléphone.
class ContactDetailHeader extends StatelessWidget {
  const ContactDetailHeader({super.key, required this.contact});

  // Contact dont les informations doivent être affichées.
  final Contact contact;

  @override
  Widget build(BuildContext context) => Column(
    // La colonne prend uniquement la hauteur nécessaire à ses éléments.
    mainAxisSize: MainAxisSize.min,
    children: [
      // Affiche l'avatar du contact avec un rayon et une taille de texte agrandis.
      ContactAvatar(contact: contact, radius: 48, fontSize: 36),

      // Espace vertical de 16 pixels logiques.
      const SizedBox(height: 16),

      // Affiche le nom complet du contact.
      Text(
        contact.nomComplet,
        textAlign: TextAlign.center,

        // Utilise le style headlineSmall défini dans le thème de l'application.
        style: Theme.of(context).textTheme.headlineSmall,
      ),

      // Espace vertical de 8 pixels logiques.
      const SizedBox(height: 8),

      // Affiche le numéro de téléphone de gauche à droite.
      Text(
        contact.telephone,
        textDirection: TextDirection.ltr,

        // Utilise le style titleMedium du thème.
        style: Theme.of(context).textTheme.titleMedium,
      ),
    ],
  );
}

