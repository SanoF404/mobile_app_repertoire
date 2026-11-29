// Importe les composants graphiques de Flutter.
import 'package:flutter/material.dart';

// Importe le modèle représentant un contact.
import '../models/contact.dart';

// Importe le widget qui affiche l'avatar du contact.
import 'contact_avatar.dart';

/// Représente une ligne de la liste des contacts.
///
/// Affiche l'avatar, le nom complet et le numéro de téléphone.
class ContactCard extends StatelessWidget {
  /// Constructeur : le contact est obligatoire,
  /// tandis que l'action au clic est facultative.
  const ContactCard({super.key, required this.contact, this.onTap});

  /// Contact dont les informations doivent être affichées.
  final Contact contact;

  /// Fonction exécutée lorsque l'utilisateur touche la carte.
  /// Elle est nullable : la carte peut être non interactive.
  final VoidCallback? onTap;

  /// Construit l'élément visuel du contact.
  @override
  Widget build(BuildContext context) => Semantics(
    // Fournit une description complète aux lecteurs d'écran.
    // Exemple : "Sami Trabelsi, 98123456".
    label: '${contact.nomComplet}, ${contact.telephone}',

    // Indique aux technologies d'assistance que cet élément
    // se comporte comme un bouton lorsqu'une action est disponible.
    button: onTap != null,

    // Évite que les éléments enfants soient annoncés séparément
    // en plus de la description globale définie par label.
    excludeSemantics: true,

    // ListTile organise les éléments de la ligne :
    // avatar, titre, sous-titre et action au toucher.
    child: ListTile(
      // Affiche l'avatar à gauche de la ligne.
      leading: ContactAvatar(contact: contact),

      // Affiche le nom complet comme titre.
      title: Text(contact.nomComplet),

      // Affiche le numéro de téléphone comme sous-titre.
      // LTR garantit une présentation de gauche à droite,
      // même lorsque l'interface utilise la langue arabe.
      subtitle: Text(contact.telephone, textDirection: TextDirection.ltr),

      // Exécute onTap lorsque l'utilisateur touche la ligne.
      onTap: onTap,
    ),
  );
}
