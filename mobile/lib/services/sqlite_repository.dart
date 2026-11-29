import 'package:sqflite/sqflite.dart'; // Bibliothèque permettant d'utiliser SQLite avec Flutter.

import '../models/contact.dart';
import '../models/contact_validator.dart';
import 'contact_repository.dart';
import 'exceptions.dart';

/// Dépôt local : les contacts sont stockés dans SQLite
/// et restent disponibles après le redémarrage de l'application.
class SqliteRepository implements ContactRepository {
  /// Constructeur : reçoit une connexion à la base SQLite.
  SqliteRepository(this.db);

  /// Instance de la base de données utilisée par ce repository.
  final Database db;

  /// Transforme un objet Contact en Map compatible avec SQLite.
  ///
  /// Les données sont préparées sous forme de paires clé-valeur.
  /// Le numéro normalisé est également enregistré pour faciliter
  /// les recherches et les comparaisons.
  Map<String, Object?> _values(Contact contact) => {
    'nom': contact.nom,
    'prenom': contact.prenom,
    'telephone': contact.telephone,

    // Enregistre le numéro sans espaces ni ponctuation.
    'telephone_normalized': normaliserTelephone(contact.telephone),
  };

  /// Récupère une page de contacts depuis la base SQLite.
  @override
  Future<ContactPage> lister({
    required int limit,
    required int offset,
    required String query,
  }) async {
    // Nettoie le texte de recherche et le convertit en minuscules.
    final search = query.trim().toLowerCase();

    // Condition SQL facultative utilisée pour filtrer les résultats.
    String? where;

    // Paramètres transmis séparément à la requête SQL.
    final whereArgs = <Object?>[];

    // Si une recherche est renseignée, prépare les conditions SQL.
    if (search.isNotEmpty) {
      // Recherche le texte dans les champs concernés.
      // Les caractères spéciaux LIKE sont échappés.
      final pattern = '%${_escapeLike(search)}%';

      // Extrait uniquement les chiffres de la recherche.
      final phoneSearch = normaliserTelephone(search);

      // Recherche dans le nom, le prénom et le téléphone.
      where =
          "LOWER(nom) LIKE ? ESCAPE '\\' OR "
          "LOWER(prenom) LIKE ? ESCAPE '\\' OR "
          "telephone LIKE ? ESCAPE '\\'";

      // Associe les valeurs aux paramètres SQL ?.
      whereArgs.addAll([pattern, pattern, pattern]);

      // Si la recherche contient des chiffres,
      // recherche également dans le numéro normalisé.
      if (phoneSearch.isNotEmpty) {
        where += " OR telephone_normalized LIKE ? ESCAPE '\\'";
        whereArgs.add('%${_escapeLike(phoneSearch)}%');
      }
    }

    // Compte le nombre total de contacts correspondant à la recherche.
    // Cette requête ne limite pas les résultats à une seule page.
    final countRows = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM persons${where == null ? '' : ' WHERE $where'}',
      whereArgs,
    );

    // Récupère les contacts correspondant aux critères.
    final rows = await db.query(
      'persons',

      // Condition de recherche, si elle existe.
      where: where,

      // Paramètres associés aux conditions SQL.
      whereArgs: where == null ? null : whereArgs,

      // Trie par nom, puis prénom sans tenir compte de la casse,
      // puis par identifiant pour stabiliser l'ordre.
      orderBy: 'nom COLLATE NOCASE, prenom COLLATE NOCASE, id',

      // Applique la pagination.
      limit: limit,
      offset: offset,
    );

    // Convertit les lignes SQLite en objets Contact
    // et retourne les résultats avec le nombre total.
    return ContactPage(
      contacts: rows.map(Contact.fromJson).toList(),
      totalCount: countRows.single['total']! as int,
    );
  }

  /// Échappe les caractères spéciaux utilisés par LIKE en SQL.
  ///
  /// % et _ possèdent une signification particulière dans LIKE.
  /// Cette méthode permet de les traiter comme des caractères normaux
  /// lorsqu'ils sont présents dans le texte recherché.
  String _escapeLike(String value) => value
      .replaceAll('\\', '\\\\')
      .replaceAll('%', '\\%')
      .replaceAll('_', '\\_');

  /// Ajoute un contact dans la table persons.
  @override
  Future<Contact> ajouter(Contact contact) async {
    // Vérifie les données avant leur insertion.
    _validate(contact);

    try {
      // Insère les données du contact dans SQLite.
      // La méthode retourne l'identifiant généré automatiquement.
      final id = await db.insert('persons', _values(contact));

      // Retourne le contact avec son nouvel identifiant.
      return contact.copyWith(id: id);
    } on DatabaseException catch (error) {
      // Si une contrainte d'unicité est violée,
      // transforme l'erreur SQLite en exception métier.
      if (error.isUniqueConstraintError()) throw DuplicatePhoneException();

      // Transmet les autres erreurs sans les masquer.
      rethrow;
    }
  }

  /// Modifie un contact existant dans la table persons.
  @override
  Future<Contact> modifier(Contact contact) async {
    // Vérifie les données avant leur modification.
    _validate(contact);

    try {
      // Met à jour les colonnes du contact correspondant à son identifiant.
      final affected = await db.update(
        'persons',
        _values(contact),

        // Utilise un paramètre pour identifier le contact à modifier.
        where: 'id = ?',
        whereArgs: [contact.id],
      );

      // Si aucune ligne n'a été modifiée,
      // le contact demandé n'existe pas.
      if (affected == 0) throw ContactNotFoundException();

      // Retourne le contact après la modification.
      return contact;
    } on DatabaseException catch (error) {
      // Détecte une violation de la contrainte d'unicité.
      if (error.isUniqueConstraintError()) throw DuplicatePhoneException();

      // Transmet les autres erreurs de base de données.
      rethrow;
    }
  }

  /// Valide les informations d'un contact avant son enregistrement.
  void _validate(Contact contact) {
    // Réutilise le validateur commun du projet.
    final issue = validateContact(
      nom: contact.nom,
      prenom: contact.prenom,
      telephone: contact.telephone,
    );

    // Déclenche une exception si une donnée n'est pas valide.
    if (issue != null) throw InvalidContactException(issue);
  }

  /// Supprime un contact à partir de son identifiant.
  @override
  Future<void> supprimer(int id) async {
    // Supprime la ligne correspondant à l'identifiant fourni.
    final affected = await db.delete(
      'persons',
      where: 'id = ?',
      whereArgs: [id],
    );

    // Si aucune ligne n'a été supprimée,
    // le contact demandé n'a pas été trouvé.
    if (affected == 0) throw ContactNotFoundException();
  }
}
