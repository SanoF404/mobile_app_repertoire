import '../services/exceptions.dart';
import 'app_localizations.dart';

/// Traduit une exception en message affichable dans la langue courante.
extension ErrorMessages on AppLocalizations {
  String messageFor(Object error) {
    if (error is DuplicatePhoneException) return duplicatePhone;
    if (error is ServerUnreachableException) return serverUnreachable;
    if (error is RequestTimeoutException) return requestTimeout;
    if (error is SessionExpiredException) return sessionExpired;
    if (error is ApiException) return error.message;
    return unknownError;
  }
}
