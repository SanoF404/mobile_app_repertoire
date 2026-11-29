// Importe les exceptions personnalisées du projet.
import '../services/exceptions.dart';

// Importe les catégories d'erreurs de validation des contacts.
import '../models/contact_validator.dart';

// Importe la classe qui contient les textes traduits de l'application.
import 'app_localizations.dart';

/// Traduit une exception en message affichable dans la langue courante.

// Extension qui ajoute la méthode messageFor à AppLocalizations.
// Elle permet d'utiliser les traductions déjà disponibles dans l'application.
extension ErrorMessages on AppLocalizations {
  // Reçoit une erreur et retourne le message adapté à son type.
  String messageFor(Object error) {
    // Vérifie si l'erreur correspond à une réponse API invalide.
    if (error is InvalidApiResponseException) return invalidResponse;

    // Vérifie si le contact contient des informations invalides.
    if (error is InvalidContactException) {
      // Identifie précisément le problème grâce à l'énumération issue.
      // Chaque valeur est associée à un message traduit.
      return switch (error.issue) {
        ContactValidationIssue.requiredField => requiredField,
        ContactValidationIssue.nameTooLong => nameTooLong,
        ContactValidationIssue.invalidPhone => invalidPhone,
      };
    }

    // Vérifie si le numéro de téléphone existe déjà.
    if (error is DuplicatePhoneException) return duplicatePhone;

    // Vérifie si le contact demandé n'existe pas.
    if (error is ContactNotFoundException) return contactNotFound;

    // Vérifie si le serveur est inaccessible.
    if (error is ServerUnreachableException) return serverUnreachable;

    // Vérifie si le délai de réponse du serveur est dépassé.
    if (error is RequestTimeoutException) return requestTimeout;

    // Vérifie si la session utilisateur a expiré.
    if (error is SessionExpiredException) return sessionExpired;

    // Traite les erreurs générales renvoyées par l'API.
    if (error is ApiException) {
      // Utilise le code de l'erreur pour choisir le message correspondant.
      // Cette instruction switch associe chaque code à une traduction.
      return switch (error.code) {
        'invalid_input' => invalidInput,
        'configuration_error' => configurationError,
        'rate_limited' => rateLimitReached,
        'contact_quota_reached' => contactQuotaReached,
        'request_too_large' => requestTooLarge,
        'invalid_credentials' => invalidCredentials,
        'email_already_used' => emailAlreadyUsed,
        'duplicate_phone' => duplicatePhone,
        'contact_not_found' => contactNotFound,
        'session_expired' => sessionExpired,

        // Si le code n'est pas reconnu, retourne le message générique.
        _ => unknownError,
      };
    }

    // Gère toutes les autres erreurs qui ne sont pas reconnues.
    return unknownError;
  }
}
