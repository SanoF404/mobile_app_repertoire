import '../services/contact_repository.dart';
import '../services/database_helper.dart';
import '../services/rest_repository.dart';
import '../services/sqlite_repository.dart';

/// Configuration du repository utilisé par l'application.
///
/// Deux modes de fonctionnement sont disponibles :
///
/// 1. Mode REST :
///    - Utilise le backend FastAPI.
///    - Les données sont récupérées via des requêtes HTTP.
///    - L'utilisateur doit s'authentifier avec un compte.
///
/// 2. Mode SQLite :
///    - Utilise une base de données locale sur l'appareil.
///    - Les données sont stockées directement dans SQLite.
///    - Aucune connexion utilisateur n'est obligatoire.
///
/// Le mode est choisi au lancement avec la variable REPOSITORY.
///
/// Par défaut, l'application utilise le mode REST.
/// Pour activer SQLite :
/// flutter run --dart-define=REPOSITORY=sqlite
const _repositoryChoice = String.fromEnvironment(
  'REPOSITORY',
  defaultValue: 'rest',
);

/// Classe responsable de la configuration du stockage de Peopleo.
///
/// Elle regroupe deux informations :
/// - Le repository utilisé pour gérer les contacts.
/// - L'obligation ou non de se connecter.
class RepositoryConfig {
  /// Constructeur de la configuration.
  ///
  /// Les deux paramètres sont obligatoires.
  const RepositoryConfig({
    required this.repository,
    required this.requiresLogin,
  });

  /// Interface commune permettant d'accéder aux opérations sur les contacts.
  ///
  /// Elle peut être implémentée par SqliteRepository ou RestRepository.
  final ContactRepository repository;

  /// Indique si l'authentification est nécessaire.
  ///
  /// true  : connexion obligatoire.
  /// false : accès sans authentification obligatoire.
  final bool requiresLogin;

  /// Méthode statique qui construit la configuration adaptée.
  ///
  /// Elle retourne un Future car l'initialisation de SQLite
  /// nécessite une opération asynchrone.
  static Future<RepositoryConfig> load() async {
    // Vérifie si le mode SQLite a été demandé au lancement.
    final useSqlite = _repositoryChoice == 'sqlite';

    // Construit la configuration selon le mode sélectionné.
    return RepositoryConfig(
      // Si SQLite est sélectionné :
      // - ouvre la base locale avec openDb().
      // - crée le repository SQLite avec cette base.
      //
      // Sinon :
      // - utilise RestRepository pour communiquer avec FastAPI.
      repository: useSqlite
          ? SqliteRepository(await openDb())
          : RestRepository(),

      // L'authentification est obligatoire uniquement en mode REST.
      requiresLogin: !useSqlite,
    );
  }
}
