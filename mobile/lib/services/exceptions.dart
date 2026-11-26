/// Erreurs métier et réseau partagées par les dépôts et le modèle.
/// Les écrans les traduisent en texte localisé (voir l10n/error_messages.dart).

/// Un contact avec le même numéro existe déjà.
class DuplicatePhoneException implements Exception {}

/// Le jeton JWT est absent, invalide ou expiré (HTTP 401).
class SessionExpiredException implements Exception {}

/// Le serveur n'est pas joignable (réseau coupé, serveur arrêté).
class ServerUnreachableException implements Exception {}

/// Le serveur n'a pas répondu à temps.
class RequestTimeoutException implements Exception {}

/// Erreur renvoyée par l'API, avec le message du champ `detail`.
class ApiException implements Exception {
  ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}
