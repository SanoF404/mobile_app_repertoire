import '../services/contact_repository.dart';
import '../services/database_helper.dart';
import '../services/rest_repository.dart';
import '../services/sqlite_repository.dart';

/// Choix du dépôt au lancement :
///   flutter run                                 -> API FastAPI (avec connexion JWT)
///   flutter run --dart-define=REPOSITORY=sqlite -> base SQLite locale (sans compte)
const _repositoryChoice = String.fromEnvironment(
  'REPOSITORY',
  defaultValue: 'rest',
);

class RepositoryConfig {
  const RepositoryConfig({
    required this.repository,
    required this.requiresLogin,
  });

  final ContactRepository repository;
  final bool requiresLogin;

  static Future<RepositoryConfig> load() async {
    final useSqlite = _repositoryChoice == 'sqlite';
    return RepositoryConfig(
      repository: useSqlite
          ? SqliteRepository(await openDb())
          : RestRepository(),
      requiresLogin: !useSqlite,
    );
  }
}
