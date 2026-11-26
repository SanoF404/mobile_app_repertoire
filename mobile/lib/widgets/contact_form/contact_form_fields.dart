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

  final TextEditingController prenomController;
  final TextEditingController nomController;
  final TextEditingController telephoneController;

  /// Erreur renvoyée par le dépôt (ex. doublon), affichée sous le téléphone.
  final String? phoneError;
  final ValueChanged<String> onPhoneChanged;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: prenomController,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: strings.firstName,
            border: const OutlineInputBorder(),
          ),
          validator: (value) =>
              validateRequis(value) == null ? null : strings.requiredField,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: nomController,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: strings.lastName,
            border: const OutlineInputBorder(),
          ),
          validator: (value) =>
              validateRequis(value) == null ? null : strings.requiredField,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: telephoneController,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          onChanged: onPhoneChanged,
          decoration: InputDecoration(
            labelText: strings.phone,
            errorText: phoneError,
            border: const OutlineInputBorder(),
          ),
          validator: (value) => validateTelephone(value ?? '') == null
              ? null
              : strings.invalidPhone,
        ),
      ],
    );
  }
}
