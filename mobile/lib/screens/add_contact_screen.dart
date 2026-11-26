import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../l10n/error_messages.dart';
import '../models/contact.dart';
import '../providers/contacts_model.dart';
import '../services/exceptions.dart';
import '../widgets/contact_form/contact_form_fields.dart';
import '../widgets/contact_form/contact_save_button.dart';

/// Formulaire validé pour ajouter un contact, ou le modifier quand un
/// Contact est passé en argument de route (Navigator.pushNamed(..., arguments)).
class AddContactScreen extends StatefulWidget {
  const AddContactScreen({super.key});

  @override
  State<AddContactScreen> createState() => _AddContactScreenState();
}

class _AddContactScreenState extends State<AddContactScreen> {
  final _key = GlobalKey<FormState>();
  final _prenom = TextEditingController();
  final _nom = TextEditingController();
  final _tel = TextEditingController();

  Contact? _initial;
  bool _prepared = false;
  bool _saving = false;
  String? _phoneError;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prepared) return;
    _prepared = true;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Contact) {
      _initial = args;
      _prenom.text = args.prenom;
      _nom.text = args.nom;
      _tel.text = args.telephone;
    }
  }

  @override
  void dispose() {
    _prenom.dispose();
    _nom.dispose();
    _tel.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    if (!_key.currentState!.validate()) return;
    final strings = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final model = context.read<ContactsModel>();
    final contact = Contact(
      id: _initial?.id,
      prenom: _prenom.text.trim(),
      nom: _nom.text.trim(),
      telephone: _tel.text.trim(),
    );
    setState(() => _saving = true);
    try {
      if (_initial == null) {
        await model.ajouter(contact);
      } else {
        await model.modifier(contact);
      }
      navigator.pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        if (error is DuplicatePhoneException) _phoneError = strings.duplicatePhone;
      });
      messenger.showSnackBar(SnackBar(content: Text(strings.messageFor(error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(_initial == null ? strings.addContact : strings.editContact),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _key,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ContactFormFields(
                  prenomController: _prenom,
                  nomController: _nom,
                  telephoneController: _tel,
                  phoneError: _phoneError,
                  onPhoneChanged: (_) {
                    if (_phoneError != null) setState(() => _phoneError = null);
                  },
                ),
                const SizedBox(height: 24),
                ContactSaveButton(saving: _saving, onPressed: _enregistrer),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
