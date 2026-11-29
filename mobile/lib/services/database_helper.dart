// Permet de construire correctement un chemin de fichier compatible avec le système.
import 'package:path/path.dart';

// Fournit les fonctions nécessaires pour ouvrir et manipuler une base SQLite.
import 'package:sqflite/sqflite.dart';

// Réutilise la fonction de normalisation des numéros de téléphone.
import '../models/contact_validator.dart';

/// Ouvre la base SQLite locale et la crée si elle n'existe pas encore.
/// Le numéro brut et sa forme normalisée sont uniques dans la base locale.
Future<Database> openDb({String? path}) async {
  // Utilise le chemin fourni en paramètre ou le répertoire standard des bases SQLite.
  // Le nom du fichier de la base est contacts.db.
  final dbPath = path ?? join(await getDatabasesPath(), 'contacts.db');

  // Ouvre la base de données et définit sa version ainsi que ses migrations.
  return openDatabase(
    dbPath,

    // Version actuelle du schéma de la base de données.
    // Cette valeur permet de détecter si une migration est nécessaire.
    version: 3,

    // Exécuté uniquement lors de la première création de la base.
    onCreate: (db, version) async {
      // Création de la table persons qui stocke les contacts.
      await db.execute(
        'CREATE TABLE persons('
        // Identifiant numérique généré automatiquement pour chaque contact.
        'id INTEGER PRIMARY KEY AUTOINCREMENT,'
        // Nom obligatoire du contact.
        ' nom TEXT NOT NULL,'
        // Prénom obligatoire du contact.
        ' prenom TEXT NOT NULL,'
        // Numéro de téléphone obligatoire et unique sous sa forme originale.
        ' telephone TEXT NOT NULL UNIQUE,'
        // Numéro de téléphone normalisé, utilisé pour détecter les doublons
        // même lorsque les numéros sont écrits avec des espaces ou des tirets.
        ' telephone_normalized TEXT NOT NULL)',
      );

      // Ajoute une contrainte d'unicité sur le numéro normalisé.
      // Deux numéros considérés comme équivalents ne peuvent donc pas
      // être enregistrés dans la même base locale.
      await db.execute(
        'CREATE UNIQUE INDEX idx_persons_telephone_normalized '
        'ON persons(telephone_normalized)',
      );

      // Crée un index pour accélérer le tri et les recherches par nom et prénom.
      // COLLATE NOCASE permet de ne pas distinguer les majuscules des minuscules.
      await db.execute(
        'CREATE INDEX idx_local_persons_name_id '
        'ON persons(nom COLLATE NOCASE, prenom COLLATE NOCASE, id)',
      );
    },

    // Exécuté lorsqu'une base existante doit passer à une version supérieure.
    // oldVersion représente l'ancienne version et newVersion la nouvelle.
    onUpgrade: (db, oldVersion, newVersion) async {
      // Migration des bases dont la version est antérieure à la version 2.
      // Elle ajoute la gestion des numéros de téléphone normalisés.
      if (oldVersion < 2) {
        // Récupère les identifiants et les numéros déjà enregistrés.
        // Ces données servent à détecter les doublons avant la migration.
        final rows = await db.query('persons', columns: ['id', 'telephone']);

        // Associe chaque numéro normalisé à la première ligne rencontrée.
        final seen = <String, Map<String, Object?>>{};

        // Contient les éventuels doublons détectés pendant la vérification.
        final duplicates = <String>[];

        // Parcourt tous les contacts existants.
        for (final row in rows) {
          // Normalise le numéro pour ignorer les espaces et la ponctuation.
          final key = normaliserTelephone(row['telephone']! as String);

          // Recherche si un numéro équivalent a déjà été rencontré.
          final previous = seen[key];

          if (previous != null) {
            // Enregistre les deux contacts concernés afin de signaler le problème.
            duplicates.add(
              'id=${previous['id']} (${previous['telephone']}) / '
              'id=${row['id']} (${row['telephone']})',
            );
          } else {
            // Mémorise le premier contact associé à ce numéro normalisé.
            seen[key] = row;
          }
        }

        // Si des doublons existent, interrompt la migration.
        // Cela évite d'appliquer une contrainte d'unicité incompatible
        // avec les données déjà présentes.
        if (duplicates.isNotEmpty) {
          throw StateError(
            'Migration téléphone interrompue : numéros équivalents déjà présents. '
            'Résolvez ces lignes manuellement sans supprimer les données : '
            '${duplicates.join('; ')}',
          );
        }

        // Ajoute la nouvelle colonne à la table existante.
        // Elle stockera les numéros sous leur forme normalisée.
        await db.execute(
          'ALTER TABLE persons ADD COLUMN telephone_normalized TEXT',
        );

        // Parcourt les contacts existants pour remplir la nouvelle colonne.
        for (final row in rows) {
          await db.update(
            'persons',
            {
              // Calcule et enregistre la version normalisée du téléphone.
              'telephone_normalized': normaliserTelephone(
                row['telephone']! as String,
              ),
            },
            // Met à jour uniquement le contact correspondant à cet identifiant.
            where: 'id = ?',
            whereArgs: [row['id']],
          );
        }

        // Crée l'index unique après avoir rempli la nouvelle colonne.
        await db.execute(
          'CREATE UNIQUE INDEX idx_persons_telephone_normalized '
          'ON persons(telephone_normalized)',
        );
      }

      // Migration des bases dont la version est antérieure à la version 3.
      // Elle ajoute un index destiné à accélérer les recherches par nom.
      if (oldVersion < 3) {
        await db.execute(
          // IF NOT EXISTS évite une erreur si l'index existe déjà.
          'CREATE INDEX IF NOT EXISTS idx_local_persons_name_id '
          'ON persons(nom COLLATE NOCASE, prenom COLLATE NOCASE, id)',
        );
      }
    },
  );
}
