/// Représente un contact dans le répertoire Peopleo.
///
/// Cette classe définit les informations associées à un contact
/// et les méthodes permettant de manipuler et convertir ses données.
class Contact {
  /// Constructeur constant permettant de créer un contact.
  ///
  /// id est facultatif, car il peut être attribué automatiquement
  /// lors de l'enregistrement dans la base de données.
  ///
  /// nom, prenom et telephone sont obligatoires.
  const Contact({
    this.id,
    required this.nom,
    required this.prenom,
    required this.telephone,
  });

  // Identifiant unique du contact.
  // Il est nullable (?) car un nouveau contact peut ne pas encore
  // avoir d'identifiant avant son enregistrement.
  final int? id;

  // Nom de famille du contact.
  final String nom;

  // Prénom du contact.
  final String prenom;

  // Numéro de téléphone du contact.
  final String telephone;

  /// Getter qui retourne le nom complet du contact.
  ///
  /// Il combine le prénom et le nom pour faciliter leur affichage
  /// dans les différentes interfaces de l'application.
  String get nomComplet => '$prenom $nom';

  /// Crée une nouvelle copie du contact en modifiant uniquement
  /// les champs transmis en paramètres.
  ///
  /// Les champs non fournis conservent leurs anciennes valeurs.
  Contact copyWith({int? id, String? nom, String? prenom, String? telephone}) =>
      Contact(
        // Si un nouvel identifiant est fourni, il est utilisé.
        // Sinon, l'identifiant actuel est conservé.
        id: id ?? this.id,
        nom: nom ?? this.nom,
        prenom: prenom ?? this.prenom,
        telephone: telephone ?? this.telephone,
      );

  /// Constructeur nommé permettant de créer un Contact
  /// à partir d'un objet JSON.
  ///
  /// Cette méthode est utile pour convertir les réponses
  /// reçues depuis le backend FastAPI.
  factory Contact.fromJson(Map<String, dynamic> json) => Contact(
    // Récupère l'identifiant et vérifie son type.
    id: json['id'] as int?,
    nom: json['nom'] as String,
    prenom: json['prenom'] as String,
    telephone: json['telephone'] as String,
  );

  /// Convertit un objet Contact en Map compatible avec JSON.
  ///
  /// Cette conversion permet notamment d'envoyer les informations
  /// du contact au backend via une requête HTTP.
  Map<String, Object?> toJson() => {
    'id': id,
    'nom': nom,
    'prenom': prenom,
    'telephone': telephone,
  };

  /// Redéfinit l'opérateur d'égalité.
  ///
  /// Deux contacts sont considérés comme égaux si leurs quatre
  /// attributs possèdent les mêmes valeurs.
  @override
  bool operator ==(Object other) =>
      other is Contact &&
      other.id == id &&
      other.nom == nom &&
      other.prenom == prenom &&
      other.telephone == telephone;

  /// Calcule le hashCode du contact à partir de ses attributs.
  ///
  /// Cette méthode est cohérente avec l'opérateur == et permet
  /// d'utiliser correctement Contact dans les collections
  /// basées sur les valeurs, comme les Set et les Map.
  @override
  int get hashCode => Object.hash(id, nom, prenom, telephone);
}
