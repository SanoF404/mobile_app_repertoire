import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Contacts'**
  String get appTitle;

  /// No description provided for @search.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un contact'**
  String get search;

  /// No description provided for @addContact.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un contact'**
  String get addContact;

  /// No description provided for @firstName.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get lastName;

  /// No description provided for @phone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get phone;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get edit;

  /// No description provided for @empty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun contact. Ajoutez votre premier contact.'**
  String get empty;

  /// No description provided for @noResults.
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat.'**
  String get noResults;

  /// No description provided for @invalidPhone.
  ///
  /// In fr, this message translates to:
  /// **'Numéro invalide'**
  String get invalidPhone;

  /// No description provided for @logout.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get logout;

  /// No description provided for @confirmDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce contact ?'**
  String get confirmDelete;

  /// No description provided for @retry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// No description provided for @close.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get close;

  /// No description provided for @language.
  ///
  /// In fr, this message translates to:
  /// **'العربية'**
  String get language;

  /// No description provided for @duplicatePhone.
  ///
  /// In fr, this message translates to:
  /// **'Ce numéro existe déjà.'**
  String get duplicatePhone;

  /// No description provided for @requiredField.
  ///
  /// In fr, this message translates to:
  /// **'Obligatoire'**
  String get requiredField;

  /// No description provided for @detail.
  ///
  /// In fr, this message translates to:
  /// **'Détail'**
  String get detail;

  /// No description provided for @editContact.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le contact'**
  String get editContact;

  /// No description provided for @serverUnreachable.
  ///
  /// In fr, this message translates to:
  /// **'Serveur injoignable. Vérifiez votre connexion.'**
  String get serverUnreachable;

  /// No description provided for @requestTimeout.
  ///
  /// In fr, this message translates to:
  /// **'Délai dépassé. Réessayez.'**
  String get requestTimeout;

  /// No description provided for @sessionExpired.
  ///
  /// In fr, this message translates to:
  /// **'Session expirée. Reconnectez-vous.'**
  String get sessionExpired;

  /// No description provided for @unknownError.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue.'**
  String get unknownError;

  /// No description provided for @contactNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Ce contact n\'existe plus.'**
  String get contactNotFound;

  /// No description provided for @invalidInput.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez les informations saisies.'**
  String get invalidInput;

  /// No description provided for @configurationError.
  ///
  /// In fr, this message translates to:
  /// **'Configuration API invalide. Utilisez une URL HTTPS. HTTP est reserve au developpement local explicitement autorise.'**
  String get configurationError;

  /// No description provided for @rateLimitReached.
  ///
  /// In fr, this message translates to:
  /// **'Vous envoyez trop de demandes. Réessayez plus tard.'**
  String get rateLimitReached;

  /// No description provided for @contactQuotaReached.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez atteint la limite de 5 000 contacts.'**
  String get contactQuotaReached;

  /// No description provided for @requestTooLarge.
  ///
  /// In fr, this message translates to:
  /// **'La requête est trop volumineuse.'**
  String get requestTooLarge;

  /// No description provided for @nameTooLong.
  ///
  /// In fr, this message translates to:
  /// **'Le nom ne peut pas dépasser 80 caractères.'**
  String get nameTooLong;

  /// No description provided for @invalidResponse.
  ///
  /// In fr, this message translates to:
  /// **'La réponse du serveur est invalide. Réessayez.'**
  String get invalidResponse;

  /// No description provided for @invalidCredentials.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail ou mot de passe incorrect.'**
  String get invalidCredentials;

  /// No description provided for @emailAlreadyUsed.
  ///
  /// In fr, this message translates to:
  /// **'Cette adresse e-mail est déjà utilisée.'**
  String get emailAlreadyUsed;

  /// No description provided for @welcome.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue'**
  String get welcome;

  /// No description provided for @getStarted.
  ///
  /// In fr, this message translates to:
  /// **'Commençons'**
  String get getStarted;

  /// No description provided for @emailAddress.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail'**
  String get emailAddress;

  /// No description provided for @password.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get confirmPassword;

  /// No description provided for @signIn.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get signIn;

  /// No description provided for @noAccount.
  ///
  /// In fr, this message translates to:
  /// **'Pas de compte ? Créez-en un'**
  String get noAccount;

  /// No description provided for @haveAccount.
  ///
  /// In fr, this message translates to:
  /// **'Déjà un compte ? Se connecter'**
  String get haveAccount;

  /// No description provided for @createAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get createAccount;

  /// No description provided for @signUpFailed.
  ///
  /// In fr, this message translates to:
  /// **'Création du compte impossible'**
  String get signUpFailed;

  /// No description provided for @fillBothFields.
  ///
  /// In fr, this message translates to:
  /// **'Remplissez les deux champs.'**
  String get fillBothFields;

  /// No description provided for @fillAllFields.
  ///
  /// In fr, this message translates to:
  /// **'Remplissez tous les champs.'**
  String get fillAllFields;

  /// No description provided for @invalidEmail.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail invalide.'**
  String get invalidEmail;

  /// No description provided for @passwordTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe doit contenir au moins 8 caractères.'**
  String get passwordTooShort;

  /// No description provided for @passwordTooLong.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe ne peut pas dépasser 128 points de code Unicode.'**
  String get passwordTooLong;

  /// No description provided for @passwordInvalidUnicode.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe contient une séquence Unicode invalide.'**
  String get passwordInvalidUnicode;

  /// No description provided for @passwordsMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas.'**
  String get passwordsMismatch;

  /// No description provided for @ok.
  ///
  /// In fr, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @contactCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun contact} =1{1 contact} other{{count} contacts}}'**
  String contactCount(int count);

  /// No description provided for @logoutServerNotConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Déconnexion locale effectuée ; le serveur n’a pas confirmé la révocation de la session.'**
  String get logoutServerNotConfirmed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
