// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Contacts';

  @override
  String get search => 'Rechercher un contact';

  @override
  String get addContact => 'Ajouter un contact';

  @override
  String get firstName => 'Prénom';

  @override
  String get lastName => 'Nom';

  @override
  String get phone => 'Téléphone';

  @override
  String get save => 'Enregistrer';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get edit => 'Modifier';

  @override
  String get empty => 'Aucun contact. Ajoutez votre premier contact.';

  @override
  String get noResults => 'Aucun résultat.';

  @override
  String get invalidPhone => 'Numéro invalide';

  @override
  String get logout => 'Se déconnecter';

  @override
  String get confirmDelete => 'Supprimer ce contact ?';

  @override
  String get retry => 'Réessayer';

  @override
  String get close => 'Fermer';

  @override
  String get language => 'العربية';

  @override
  String get duplicatePhone => 'Ce numéro existe déjà.';

  @override
  String get requiredField => 'Obligatoire';

  @override
  String get detail => 'Détail';

  @override
  String get editContact => 'Modifier le contact';

  @override
  String get serverUnreachable =>
      'Serveur injoignable. Vérifiez votre connexion.';

  @override
  String get requestTimeout => 'Délai dépassé. Réessayez.';

  @override
  String get sessionExpired => 'Session expirée. Reconnectez-vous.';

  @override
  String get unknownError => 'Une erreur est survenue.';

  @override
  String get welcome => 'Bienvenue';

  @override
  String get getStarted => 'Commençons';

  @override
  String get emailAddress => 'Adresse e-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get signIn => 'Se connecter';

  @override
  String get noAccount => 'Pas de compte ? Créez-en un';

  @override
  String get haveAccount => 'Déjà un compte ? Se connecter';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get signUpFailed => 'Création du compte impossible';

  @override
  String get fillBothFields => 'Remplissez les deux champs.';

  @override
  String get fillAllFields => 'Remplissez tous les champs.';

  @override
  String get invalidEmail => 'Adresse e-mail invalide.';

  @override
  String get passwordTooShort =>
      'Le mot de passe doit contenir au moins 8 caractères.';

  @override
  String get passwordsMismatch => 'Les mots de passe ne correspondent pas.';

  @override
  String get ok => 'OK';

  @override
  String contactCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contacts',
      one: '1 contact',
      zero: 'Aucun contact',
    );
    return '$_temp0';
  }
}
