import 'package:sqflite/sqflite.dart';

import '../models/contact.dart';
import 'contact_repository.dart';
import 'exceptions.dart';

/// Dépôt local : les contacts survivent au redémarrage de l'application.
class SqliteRepository implements ContactRepository {
  SqliteRepository(this.db);

  final Database db;

  Map<String, Object?> _values(Contact contact) => {
    'nom': contact.nom,
    'prenom': contact.prenom,
    'telephone': contact.telephone,
  };

  @override
  Future<List<Contact>> lister() async {
    final rows = await db.query(
      'persons',
      orderBy: 'nom COLLATE NOCASE, prenom COLLATE NOCASE',
    );
    return rows.map(Contact.fromJson).toList();
  }

  @override
  Future<Contact> ajouter(Contact contact) async {
    try {
      final id = await db.insert('persons', _values(contact));
      return contact.copyWith(id: id);
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) throw DuplicatePhoneException();
      rethrow;
    }
  }

  @override
  Future<Contact> modifier(Contact contact) async {
    try {
      await db.update(
        'persons',
        _values(contact),
        where: 'id = ?',
        whereArgs: [contact.id],
      );
      return contact;
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) throw DuplicatePhoneException();
      rethrow;
    }
  }

  @override
  Future<void> supprimer(int id) async {
    await db.delete('persons', where: 'id = ?', whereArgs: [id]);
  }
}
