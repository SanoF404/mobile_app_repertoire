/// Retourne null si le numéro est valide, sinon un message d'erreur.
String? validateTelephone(String value) {
  if (!RegExp(r'^\+?[0-9 ()-]{6,20}$').hasMatch(value.trim())) {
    return 'Numéro invalide';
  }
  return null;
}

/// Retourne null si le champ n'est pas vide.
String? validateRequis(String? value) =>
    (value == null || value.trim().isEmpty) ? 'Obligatoire' : null;

/// Garde uniquement les chiffres : "+98-123 456" et "98123456" se comparent
/// ainsi comme identiques (détection des doublons et recherche).
String normaliserTelephone(String value) =>
    value.replaceAll(RegExp(r'[^0-9]'), '');
