import 'package:flutter/material.dart';

import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../services/auth_service.dart';

/// AuthGate contrôle l'accès à l'application au démarrage.
///
/// Il vérifie si un token d'authentification est disponible :
/// - Si un token existe : affiche la page d'accueil.
/// - Si aucun token n'existe : affiche la page de connexion.
///
/// FutureBuilder permet d'attendre le résultat de cette vérification.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) => FutureBuilder<String?>(
    // Appelle AuthService.token() pour récupérer le token enregistré.
    // Cette opération est asynchrone et retourne un Future<String?>.
    future: AuthService.token(),

    // Le builder construit l'interface selon l'état de récupération du token.
    builder: (context, snapshot) {
      // Vérifie si la récupération du token est encore en cours.
      // Pendant cette attente, un indicateur de chargement est affiché.
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(
          body: Center(
            // Indicateur circulaire signalant que le chargement est en cours.
            child: CircularProgressIndicator(),
          ),
        );
      }

      // Une fois la récupération terminée :
      // - snapshot.data == null : aucun token, affichage de LoginScreen.
      // - snapshot.data != null : token présent, affichage de HomeScreen.
      return snapshot.data == null ? const LoginScreen() : const HomeScreen();
    },
  );
}
