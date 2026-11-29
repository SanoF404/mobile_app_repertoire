import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:repertoire_app/models/contact.dart';
import 'package:repertoire_app/services/exceptions.dart';
import 'package:repertoire_app/services/sqlite_repository.dart';

class _MissingRowDatabase extends Fake implements Database {
  @override
  Future<int> update(
    String table,
    Map<String, Object?> values, {
    String? where,
    List<Object?>? whereArgs,
    ConflictAlgorithm? conflictAlgorithm,
  }) async => 0;

  @override
  Future<int> delete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) async => 0;
}

class _DuplicateDatabaseException extends DatabaseException {
  _DuplicateDatabaseException()
    : super('UNIQUE constraint failed: persons.telephone_normalized');

  @override
  int? getResultCode() => null;

  @override
  Object? get result => null;
}

class _DuplicateInsertDatabase extends Fake implements Database {
  @override
  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    String? nullColumnHack,
    ConflictAlgorithm? conflictAlgorithm,
  }) async => throw _DuplicateDatabaseException();
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('SQLite local recherche globalement et renvoie les pages', () async {
    final db = await databaseFactory.openDatabase(inMemoryDatabasePath);
    await db.execute(
      'CREATE TABLE persons('
      'id INTEGER PRIMARY KEY, nom TEXT NOT NULL, prenom TEXT NOT NULL, '
      'telephone TEXT NOT NULL, telephone_normalized TEXT NOT NULL)',
    );
    await db.execute(
      'CREATE INDEX idx_local_persons_name_id '
      'ON persons(nom COLLATE NOCASE, prenom COLLATE NOCASE, id)',
    );
    await db.transaction((txn) async {
      for (var index = 0; index < 55; index++) {
        await txn.insert('persons', {
          'id': index + 1,
          'nom': index == 54
              ? 'Rare'
              : 'Contact ${index.toString().padLeft(2, '0')}',
          'prenom': 'Test',
          'telephone': '7${index.toString().padLeft(7, '0')}',
          'telephone_normalized': '7${index.toString().padLeft(7, '0')}',
        });
      }
    });
    final repository = SqliteRepository(db);

    final first = await repository.lister(limit: 50, offset: 0, query: '');
    final last = await repository.lister(limit: 50, offset: 50, query: '');
    final search = await repository.lister(limit: 50, offset: 0, query: 'rare');
    final beyond = await repository.lister(limit: 50, offset: 55, query: '');

    expect(first.contacts, hasLength(50));
    expect(first.totalCount, 55);
    expect(last.contacts, hasLength(5));
    expect(search.contacts.single.nom, 'Rare');
    expect(search.totalCount, 1);
    expect(beyond.contacts, isEmpty);
    expect(beyond.totalCount, 55);
    await db.close();
  });

  const contact = Contact(
    id: 999,
    nom: 'Trabelsi',
    prenom: 'Sami',
    telephone: '98123456',
  );

  test('modifier un contact absent lève ContactNotFoundException', () async {
    final repo = SqliteRepository(_MissingRowDatabase());
    await expectLater(
      repo.modifier(contact),
      throwsA(isA<ContactNotFoundException>()),
    );
  });

  test('supprimer un contact absent lève ContactNotFoundException', () async {
    final repo = SqliteRepository(_MissingRowDatabase());
    await expectLater(
      repo.supprimer(contact.id!),
      throwsA(isA<ContactNotFoundException>()),
    );
  });

  test('un conflit UNIQUE SQLite devient DuplicatePhoneException', () async {
    final repo = SqliteRepository(_DuplicateInsertDatabase());
    await expectLater(
      repo.ajouter(contact),
      throwsA(isA<DuplicatePhoneException>()),
    );
  });

  test(
    'le dÃ©pÃ´t SQLite refuse les numÃ©ros invalides avant la base',
    () async {
      final repo = SqliteRepository(_DuplicateInsertDatabase());
      await expectLater(
        repo.ajouter(contact.copyWith(telephone: '------')),
        throwsA(isA<InvalidContactException>()),
      );
    },
  );
}
