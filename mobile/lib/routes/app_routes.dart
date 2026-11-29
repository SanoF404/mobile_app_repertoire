import 'package:flutter/widgets.dart';

import '../app/auth_gate.dart';
import '../screens/add_contact_screen.dart';
import '../screens/detail_screen.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/sign_up_screen.dart';
import 'route_names.dart';

/// Classe responsable de la définition des routes de l'application.
///
/// Chaque route associe un chemin à un écran Flutter.
/// MaterialApp utilise cette table pour construire l'écran demandé.
abstract final class AppRoutes {
  /// Construit et retourne la table des routes de l'application.
  ///
  /// Le paramètre requiresLogin détermine si l'authentification
  /// est nécessaire pour accéder à l'application.
  static Map<String, WidgetBuilder> build({required bool requiresLogin}) => {
    // Route principale :
    // - Si la connexion est obligatoire, AuthGate vérifie le token.
    // - Sinon, l'utilisateur accède directement à l'accueil.
    RouteNames.root: (_) =>
        requiresLogin ? const AuthGate() : HomeScreen(canLogout: requiresLogin),

    // Route permettant d'afficher l'écran de connexion.
    RouteNames.login: (_) => const LoginScreen(),

    // Route permettant d'afficher l'écran de création de compte.
    RouteNames.signUp: (_) => const SignUpScreen(),

    // Route de l'écran principal contenant la liste des contacts.
    // canLogout indique si le bouton de déconnexion est disponible.
    RouteNames.home: (_) => HomeScreen(canLogout: requiresLogin),

    // Route permettant d'ajouter un nouveau contact.
    RouteNames.addContact: (_) => const AddContactScreen(),

    // Route permettant d'afficher les détails d'un contact.
    RouteNames.detail: (_) => const DetailScreen(),
  };
}
