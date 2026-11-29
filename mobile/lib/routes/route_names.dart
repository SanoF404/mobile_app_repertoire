/// Classe qui centralise les noms des routes de l'application.
///
/// Chaque constante représente un chemin de navigation.
/// Cela évite de répéter les chaînes de caractères
/// directement dans les différents écrans.
abstract final class RouteNames {
  // Route principale de l'application.
  static const root = '/';

  // Route de connexion.
  static const login = '/login';

  // Route de création de compte.
  static const signUp = '/signup';

  // Route de la page d'accueil.
  static const home = '/home';

  // Route d'ajout d'un contact.
  static const addContact = '/add';

  // Route des détails d'un contact.
  static const detail = '/detail';
}
