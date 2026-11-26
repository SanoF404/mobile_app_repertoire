/// Un contact du répertoire.
class Contact {
  const Contact({
    this.id,
    required this.nom,
    required this.prenom,
    required this.telephone,
  });

  final int? id;
  final String nom;
  final String prenom;
  final String telephone;

  String get nomComplet => '$prenom $nom';

  /// Copie le contact en remplaçant uniquement les champs fournis.
  Contact copyWith({int? id, String? nom, String? prenom, String? telephone}) =>
      Contact(
        id: id ?? this.id,
        nom: nom ?? this.nom,
        prenom: prenom ?? this.prenom,
        telephone: telephone ?? this.telephone,
      );

  factory Contact.fromJson(Map<String, dynamic> json) => Contact(
    id: json['id'] as int?,
    nom: json['nom'] as String,
    prenom: json['prenom'] as String,
    telephone: json['telephone'] as String,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'nom': nom,
    'prenom': prenom,
    'telephone': telephone,
  };

  @override
  bool operator ==(Object other) =>
      other is Contact &&
      other.id == id &&
      other.nom == nom &&
      other.prenom == prenom &&
      other.telephone == telephone;

  @override
  int get hashCode => Object.hash(id, nom, prenom, telephone);
}
