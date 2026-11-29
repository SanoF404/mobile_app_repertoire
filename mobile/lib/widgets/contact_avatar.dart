// Importe les composants graphiques de Flutter.
import 'package:flutter/material.dart';

// Importe le modèle représentant un contact.
import '../models/contact.dart';

/// Affiche une pastille ronde contenant l'initiale du prénom.
///
/// Ce composant est réutilisé dans la liste des contacts
/// et dans l'écran de détail.
class ContactAvatar extends StatelessWidget {
  /// Constructeur avec le contact obligatoire
  /// et deux paramètres de personnalisation facultatifs.
  const ContactAvatar({
    super.key,
    required this.contact,
    this.radius,
    this.fontSize,
  });

  /// Contact dont le prénom sera utilisé pour générer l'initiale.
  final Contact contact;

  /// Rayon de l'avatar.
  /// S'il est null, CircleAvatar utilise sa valeur par défaut.
  final double? radius;

  /// Taille de la police de l'initiale.
  /// S'il est null, le style par défaut est conservé.
  final double? fontSize;

  /// Construit l'avatar circulaire.
  @override
  Widget build(BuildContext context) => CircleAvatar(
    // Définit la taille de l'avatar si un rayon est fourni.
    radius: radius,

    // Affiche la première lettre du prénom en majuscule.
    // Si le prénom est vide, affiche un point d'interrogation.
    child: Text(
      contact.prenom.isEmpty ? '?' : contact.prenom[0].toUpperCase(),

      // Applique une taille de police personnalisée
      // uniquement si fontSize a été renseigné.
      style: fontSize == null ? null : TextStyle(fontSize: fontSize),
    ),
  );
}
