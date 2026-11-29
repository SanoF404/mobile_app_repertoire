/// Retourne null si le numéro est valide, sinon un message d'erreur.
String? validateTelephone(String value) {
  // RegExp permet de vérifier le numéro à l'aide d'une expression régulière.
  // ^ : début de la chaîne.
  // \+? : signe + facultatif.
  // [0-9 ()-] : chiffres, espaces, parenthèses et tirets autorisés.
  // {6,20} : entre 6 et 20 caractères autorisés.
  // $ : fin de la chaîne.
  if (!RegExp(r'^\+?[0-9 ()-]{6,20}$').hasMatch(value.trim())) {
    return 'Numéro invalide';
  }

  // Retourne null lorsque la validation réussit.
  return null;
}

/// Retourne null si le champ n'est pas vide.
String? validateRequis(String? value) =>
    // Vérifie si la valeur est null ou contient uniquement des espaces.
    // trim() supprime les espaces au début et à la fin.
    // Si le champ est vide, retourne un message d'erreur.
    (value == null || value.trim().isEmpty) ? 'Obligatoire' : null;

/// Garde uniquement les chiffres : "+98-123 456" et "98123456" se comparent
/// ainsi comme identiques (détection des doublons et recherche).
String normaliserTelephone(String value) =>
    // Supprime tous les caractères qui ne sont pas des chiffres.
    // Exemple : "+98-123 456" devient "98123456".
    value.replaceAll(RegExp(r'[^0-9]'), '');
