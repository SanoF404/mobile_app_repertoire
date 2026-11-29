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

  // Crée l'état associé au formulaire.
  @override
  State<AddContactScreen> createState() => _AddContactScreenState();
}

// Contient les contrôleurs, les états et la logique du formulaire.
class _AddContactScreenState extends State<AddContactScreen> {
  // Identifiant permettant de contrôler et valider le formulaire.
  final _key = GlobalKey<FormState>();

  // Contrôleur du champ prénom.
  final _prenom = TextEditingController();

  // Contrôleur du champ nom.
  final _nom = TextEditingController();

  // Contrôleur du champ téléphone.
  final _tel = TextEditingController();

  // Contact initial : null pour un ajout, renseigné pour une modification.
  Contact? _initial;

  // Indique si la préparation initiale du formulaire a déjà été effectuée.
  bool _prepared = false;

  // Indique si l'enregistrement est en cours.
  bool _saving = false;

  // Stocke une éventuelle erreur liée au numéro de téléphone.
  String? _phoneError;

  // Appelée lorsque les dépendances du widget changent.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Évite de remplir plusieurs fois les champs.
    if (_prepared) return;
    _prepared = true;

    // Récupère les arguments transmis à la route.
    final args = ModalRoute.of(context)?.settings.arguments;

    // Si l'argument est un Contact, il s'agit d'une modification.
    if (args is Contact) {
      _initial = args;

      // Préremplit les champs avec les informations du contact existant.
      _prenom.text = args.prenom;
      _nom.text = args.nom;
      _tel.text = args.telephone;
    }
  }

  // Libère les ressources des contrôleurs lorsque l'écran est détruit.
  @override
  void dispose() {
    _prenom.dispose();
    _nom.dispose();
    _tel.dispose();
    super.dispose();
  }

  // Valide les champs puis ajoute ou modifie le contact.
  Future<void> _enregistrer() async {
    // Lance la validation de tous les champs du formulaire.
    // Si au moins un champ est invalide, arrête l'enregistrement.
    if (!_key.currentState!.validate()) return;

    // Récupère les messages traduits.
    final strings = AppLocalizations.of(context)!;

    // Récupère le gestionnaire des messages temporaires.
    final messenger = ScaffoldMessenger.of(context);

    // Récupère le navigateur pour revenir à l'écran précédent.
    final navigator = Navigator.of(context);

    // Récupère le modèle des contacts sans écouter ses changements.
    final model = context.read<ContactsModel>();

    // Construit un nouvel objet Contact à partir des valeurs saisies.
    final contact = Contact(
      // Conserve l'identifiant lors d'une modification.
      // Il reste null lors de la création d'un nouveau contact.
      id: _initial?.id,

      // Supprime les espaces inutiles autour des valeurs saisies.
      prenom: _prenom.text.trim(),
      nom: _nom.text.trim(),
      telephone: _tel.text.trim(),
    );

    // Active l'état d'enregistrement.
    setState(() => _saving = true);

    try {
      // Si aucun contact initial n'existe, il faut créer un contact.
      if (_initial == null) {
        await model.ajouter(contact);
      } else {
        // Sinon, il faut modifier le contact existant.
        await model.modifier(contact);
      }

      // Ferme le formulaire après une opération réussie.
      // La valeur true est renvoyée à l'écran précédent.
      navigator.pop(true);
    } catch (error) {
      // Vérifie que l'écran existe toujours avant de modifier son état.
      if (!mounted) return;

      // Désactive le chargement et traite une éventuelle erreur de doublon.
      setState(() {
        _saving = false;
        if (error is DuplicatePhoneException)
          _phoneError = strings.duplicatePhone;
      });

      // Affiche un message d'erreur traduit.
      messenger.showSnackBar(
        SnackBar(content: Text(strings.messageFor(error))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Récupère les textes traduits.
    final strings = AppLocalizations.of(context)!;

    return Scaffold(
      // Le titre dépend du mode : ajout ou modification.
      appBar: AppBar(
        title: Text(
          _initial == null ? strings.addContact : strings.editContact,
        ),
      ),

      // Évite que le contenu passe sous les éléments système.
      body: SafeArea(
        // Permet de faire défiler le formulaire si nécessaire.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),

          // Regroupe les champs dans un formulaire Flutter.
          child: Form(
            key: _key,

            // Affiche les erreurs de validation pendant l'interaction.
            autovalidateMode: AutovalidateMode.onUserInteraction,

            child: Column(
              // Les enfants occupent toute la largeur disponible.
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Affiche les champs prénom, nom et téléphone.
                ContactFormFields(
                  prenomController: _prenom,
                  nomController: _nom,
                  telephoneController: _tel,
                  phoneError: _phoneError,

                  // Efface l'erreur de doublon lorsque l'utilisateur
                  // modifie à nouveau le numéro de téléphone.
                  onPhoneChanged: (_) {
                    if (_phoneError != null) setState(() => _phoneError = null);
                  },
                ),

                const SizedBox(height: 24),

                // Bouton d'enregistrement avec état de chargement.
                ContactSaveButton(saving: _saving, onPressed: _enregistrer),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
