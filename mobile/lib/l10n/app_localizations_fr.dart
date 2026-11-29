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
  String get contactNotFound => 'Ce contact n\'existe plus.';

  @override
  String get invalidInput => 'Vérifiez les informations saisies.';

  @override
  String get configurationError =>
      'Configuration API invalide. Utilisez une URL HTTPS. HTTP est reserve au developpement local explicitement autorise.';

  @override
  String get rateLimitReached =>
      'Vous envoyez trop de demandes. Réessayez plus tard.';

  @override
  String get contactQuotaReached =>
      'Vous avez atteint la limite de 5 000 contacts.';

  @override
  String get requestTooLarge => 'La requête est trop volumineuse.';

  @override
  String get nameTooLong => 'Le nom ne peut pas dépasser 80 caractères.';

  @override
  String get invalidResponse =>
      'La réponse du serveur est invalide. Réessayez.';

  @override
  String get invalidCredentials => 'Adresse e-mail ou mot de passe incorrect.';

  @override
  String get emailAlreadyUsed => 'Cette adresse e-mail est déjà utilisée.';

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
  String get passwordTooLong =>
      'Le mot de passe ne peut pas dépasser 128 points de code Unicode.';

  @override
  String get passwordInvalidUnicode =>
      'Le mot de passe contient une séquence Unicode invalide.';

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

  @override
  String get logoutServerNotConfirmed =>
      'Déconnexion locale effectuée ; le serveur n’a pas confirmé la révocation de la session.';
}
