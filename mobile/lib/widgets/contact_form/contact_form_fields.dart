import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/contact_validator.dart';

/// Les trois champs du formulaire de contact : prénom, nom, téléphone.
/// À placer dans un Form : les validateurs sont appelés par le Form parent.
class ContactFormFields extends StatelessWidget {
  const ContactFormFields({
    super.key,
    required this.prenomController,
    required this.nomController,
    required this.telephoneController,
    required this.phoneError,
    required this.onPhoneChanged,
  });

  // Contrôleurs permettant de lire et modifier le contenu des champs.
  final TextEditingController prenomController;
  final TextEditingController nomController;
  final TextEditingController telephoneController;

  /// Erreur renvoyée par le dépôt (ex. doublon), affichée sous le téléphone.
  final String? phoneError;

  // Fonction appelée lorsque le contenu du champ téléphone change.
  final ValueChanged<String> onPhoneChanged;

  @override
  Widget build(BuildContext context) {
    // Récupère les traductions correspondant à la langue sélectionnée.
    final strings = AppLocalizations.of(context)!;

    // Organise verticalement les trois champs de saisie.
    return Column(
      mainAxisSize: MainAxisSize.min,

      // Étire les champs pour qu'ils occupent toute la largeur disponible.
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Champ de saisie du prénom.
        TextFormField(
          // Associe le champ à son contrôleur.
          controller: prenomController,

          // Met automatiquement une majuscule au début des mots.
          textCapitalization: TextCapitalization.words,

          // Affiche l'action "Suivant" sur le clavier.
          textInputAction: TextInputAction.next,

          // Définit le libellé et la bordure du champ.
          decoration: InputDecoration(
            labelText: strings.firstName,
            border: const OutlineInputBorder(),
          ),

          // Vérifie la validité du prénom et retourne un message traduit.
          validator: (value) => switch (validateContactName(value)) {
            null => null,
            ContactValidationIssue.requiredField => strings.requiredField,
            ContactValidationIssue.nameTooLong => strings.nameTooLong,
            ContactValidationIssue.invalidPhone => strings.invalidPhone,
          },
        ),

        // Espace vertical entre le prénom et le nom.
        const SizedBox(height: 16),

        // Champ de saisie du nom.
        TextFormField(
          controller: nomController,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: strings.lastName,
            border: const OutlineInputBorder(),
          ),

          // Applique la même validation que pour le prénom.
          validator: (value) => switch (validateContactName(value)) {
            null => null,
            ContactValidationIssue.requiredField => strings.requiredField,
            ContactValidationIssue.nameTooLong => strings.nameTooLong,
            ContactValidationIssue.invalidPhone => strings.invalidPhone,
          },
        ),

        // Espace vertical entre le nom et le téléphone.
        const SizedBox(height: 16),

        // Champ de saisie du numéro de téléphone.
        TextFormField(
          controller: telephoneController,

          // Affiche un clavier adapté à la saisie d'un numéro.
          keyboardType: TextInputType.phone,

          // Force la saisie de gauche à droite, même en interface arabe.
          textDirection: TextDirection.ltr,

          // Informe le widget parent lorsque le numéro change.
          onChanged: onPhoneChanged,

          decoration: InputDecoration(
            labelText: strings.phone,

            // Affiche une éventuelle erreur transmise par le parent.
            errorText: phoneError,
            border: const OutlineInputBorder(),
          ),

          // Vérifie le format du téléphone et affiche un message traduit
          // si le numéro ne respecte pas les règles de validation.
          validator: (value) => validateTelephone(value ?? '') == null
              ? null
              : strings.invalidPhone,
        ),
      ],
    );
  }
}
