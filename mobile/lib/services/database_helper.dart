import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Ouvre (et crée au premier lancement) la base SQLite locale.
/// Le numéro est UNIQUE : un doublon fait échouer l'insertion.
Future<Database> openDb({String? path}) async {
  final dbPath = path ?? join(await getDatabasesPath(), 'contacts.db');
  return openDatabase(
    dbPath,
    version: 1,
    onCreate: (db, version) => db.execute(
      'CREATE TABLE persons('
      'id INTEGER PRIMARY KEY AUTOINCREMENT,'
      ' nom TEXT NOT NULL,'
      ' prenom TEXT NOT NULL,'
      ' telephone TEXT NOT NULL UNIQUE)',
    ),
  );
}
