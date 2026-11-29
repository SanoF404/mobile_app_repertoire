import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:repertoire_app/services/database_helper.dart';

void main() {
  late Directory temporaryDirectory;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp('peopleo_migration_');
  });

  tearDown(() async {
    if (await temporaryDirectory.exists()) {
      await temporaryDirectory.delete(recursive: true);
    }
  });

  Future<String> createVersionOneDatabase(List<String> phones) async {
    final filePath = path.join(temporaryDirectory.path, 'contacts.db');
    final oldDb = await databaseFactory.openDatabase(
      filePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute(
            'CREATE TABLE persons('
            'id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'nom TEXT NOT NULL, prenom TEXT NOT NULL, telephone TEXT NOT NULL UNIQUE)',
          );
          for (var i = 0; i < phones.length; i++) {
            await db.insert('persons', {
              'nom': 'Nom $i',
              'prenom': 'Prénom $i',
              'telephone': phones[i],
            });
          }
        },
      ),
    );
    await oldDb.close();
    return filePath;
  }

  test('migre une vraie base v1, conserve les lignes et permet la réouverture', () async {
    final filePath = await createVersionOneDatabase(['98 123 456', '+216 55-987-654']);

    var db = await openDb(path: filePath);
    expect(await db.getVersion(), 3);
    expect(
      (await db.query('persons', orderBy: 'id'))
          .map((row) => row['telephone'])
          .toList(),
      ['98 123 456', '+216 55-987-654'],
    );
    expect(
      (await db.query('persons', orderBy: 'id'))
          .map((row) => row['telephone_normalized'])
          .toList(),
      ['98123456', '21655987654'],
    );
    final indexes = await db.rawQuery('PRAGMA index_list(persons)');
    expect(indexes.any((row) => row['name'] == 'idx_persons_telephone_normalized' && row['unique'] == 1), isTrue);
    expect(indexes.any((row) => row['name'] == 'idx_local_persons_name_id'), isTrue);
    await expectLater(
      db.insert('persons', {
        'nom': 'Doublon',
        'prenom': 'Test',
        'telephone': '98123456',
        'telephone_normalized': '98123456',
      }),
      throwsA(isA<DatabaseException>()),
    );
    await db.close();

    db = await openDb(path: filePath);
    expect(await db.getVersion(), 3);
    expect(await db.query('persons'), hasLength(2));
    await db.close();
  });

  test('interrompt la migration en cas de doublons sans modifier la base v1', () async {
    final filePath = await createVersionOneDatabase(['98 123 456', '+98-123-456']);
    await expectLater(openDb(path: filePath), throwsA(isA<StateError>()));

    final db = await databaseFactory.openDatabase(filePath);
    expect(await db.getVersion(), 1);
    expect(await db.query('persons', orderBy: 'id'), hasLength(2));
    final columns = await db.rawQuery('PRAGMA table_info(persons)');
    expect(columns.any((row) => row['name'] == 'telephone_normalized'), isFalse);
    final indexes = await db.rawQuery('PRAGMA index_list(persons)');
    expect(indexes.any((row) => row['name'] == 'idx_persons_telephone_normalized'), isFalse);
    await db.close();
  });
}
