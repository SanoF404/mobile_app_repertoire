// Longueur minimale autorisée pour un nouveau mot de passe.
const minNewPasswordCodePoints = 8;

// Longueur maximale autorisée pour un nouveau mot de passe.
const maxNewPasswordCodePoints = 128;

// Énumération des différents problèmes possibles lors de la validation.
enum PasswordValidationIssue { tooShort, tooLong, invalidUnicode }

/// Compte les valeurs scalaires Unicode, comme le comptage des points de code
/// effectué par Python.
/// Retourne null si une paire de substitution UTF-16 est incorrecte.
int? unicodeScalarLength(String value) {
  // Récupère les unités de code UTF-16 de la chaîne.
  final units = value.codeUnits;

  // Compteur du nombre de valeurs scalaires Unicode.
  var count = 0;

  // Parcourt toutes les unités UTF-16.
  for (var index = 0; index < units.length; index++) {
    final unit = units[index];

    // Vérifie si l'unité est un substitut haut (High Surrogate).
    if (unit >= 0xD800 && unit <= 0xDBFF) {
      // Un substitut haut doit être suivi d'un substitut bas.
      // Si ce n'est pas le cas, la séquence Unicode est invalide.
      if (index + 1 >= units.length ||
          units[index + 1] < 0xDC00 ||
          units[index + 1] > 0xDFFF) {
        return null;
      }

      // Ignore l'unité suivante, car les deux unités représentent
      // ensemble un seul point de code Unicode.
      index++;

      // Vérifie si une unité est un substitut bas isolé.
    } else if (unit >= 0xDC00 && unit <= 0xDFFF) {
      return null;
    }

    // Incrémente le compteur d'une valeur scalaire Unicode.
    count++;
  }

  // Retourne le nombre total de valeurs scalaires Unicode.
  return count;
}

// Vérifie si un nouveau mot de passe respecte les limites définies.
PasswordValidationIssue? validateNewPassword(String value) {
  // Calcule le nombre de valeurs scalaires Unicode.
  final count = unicodeScalarLength(value);

  // Si la séquence Unicode est incorrecte, retourne cette erreur.
  if (count == null) return PasswordValidationIssue.invalidUnicode;

  // Vérifie que le mot de passe respecte la longueur minimale.
  if (count < minNewPasswordCodePoints) return PasswordValidationIssue.tooShort;

  // Vérifie que le mot de passe ne dépasse pas la longueur maximale.
  if (count > maxNewPasswordCodePoints) return PasswordValidationIssue.tooLong;

  // Retourne null si toutes les vérifications sont réussies.
  return null;
}
