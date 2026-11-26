import 'package:flutter/widgets.dart';

import '../app/auth_gate.dart';
import '../screens/add_contact_screen.dart';
import '../screens/detail_screen.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/sign_up_screen.dart';
import 'route_names.dart';

/// Table des routes de MaterialApp.
abstract final class AppRoutes {
  static Map<String, WidgetBuilder> build({required bool requiresLogin}) => {
    RouteNames.root: (_) =>
        requiresLogin ? const AuthGate() : HomeScreen(canLogout: requiresLogin),
    RouteNames.login: (_) => const LoginScreen(),
    RouteNames.signUp: (_) => const SignUpScreen(),
    RouteNames.home: (_) => HomeScreen(canLogout: requiresLogin),
    RouteNames.addContact: (_) => const AddContactScreen(),
    RouteNames.detail: (_) => const DetailScreen(),
  };
}
