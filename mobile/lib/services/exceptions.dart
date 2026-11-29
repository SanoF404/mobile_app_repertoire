// Importe l'énumération ContactValidationIssue pour identifier
// précisément le problème rencontré lors de la validation d'un contact.
import '../models/contact_validator.dart';

// Erreurs métier et réseau partagées par les dépôts et le modèle.
// Les écrans les traduisent en texte localisé (voir l10n/error_messages.dart).

/// Signale qu'un contact possède déjà le même numéro de téléphone.
class DuplicatePhoneException implements Exception {}

/// Signale que le contact demandé n'existe pas dans le dépôt courant.
class ContactNotFoundException implements Exception {}

/// Signale qu'un contact ne respecte pas les règles de validation.
class InvalidContactException implements Exception {
  // Conserve la catégorie précise de l'erreur de validation.
  InvalidContactException(this.issue);

  // Contient par exemple requiredField, nameTooLong ou invalidPhone.
  // L'écran peut utiliser cette valeur pour afficher le bon message.
  final ContactValidationIssue issue;
}

/// Signale que la réponse reçue de l'API est incorrecte
/// ou ne respecte pas le format attendu par l'application.
class InvalidApiResponseException implements Exception {}

/// Signale que le jeton JWT est absent, invalide ou expiré (HTTP 401).
class SessionExpiredException implements Exception {}

/// Signale que le serveur est inaccessible, par exemple
/// lorsque la connexion réseau est coupée ou que le serveur est arrêté.
class ServerUnreachableException implements Exception {}

/// Signale que le serveur n'a pas répondu dans le délai autorisé.
class RequestTimeoutException implements Exception {}

/// Représente une erreur renvoyée par l'API, avec un message et un code.
class ApiException implements Exception {
  // Initialise le message et attribue un code générique par défaut.
  ApiException(this.message, {this.code = 'server_error'});

  // Message associé à l'erreur.
  final String message;

  // Code permettant d'identifier la catégorie de l'erreur.
  final String code;

  // Retourne le message lorsque l'exception est convertie en chaîne.
  @override
  String toString() => message;
}
