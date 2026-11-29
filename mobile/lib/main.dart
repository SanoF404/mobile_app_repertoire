import 'package:flutter/widgets.dart';

import 'app/peopleo_app.dart';
import 'app/repository_config.dart';

/// Point d'entrée principal de l'application Peopleo.
///
/// Cette fonction initialise Flutter, charge la configuration
/// du stockage et démarre l'application avec le repository choisi.
Future<void> main() async {
  // Initialise le moteur Flutter avant d'utiliser des fonctionnalités
  // qui nécessitent une communication avec les plateformes natives.
  WidgetsFlutterBinding.ensureInitialized();

  // Charge la configuration de l'application de manière asynchrone.
  // Le repository utilisé sera SQLite (local) ou REST (backend FastAPI),
  // selon la configuration définie dans RepositoryConfig.
  final config = await RepositoryConfig.load();

  // runApp() démarre l'application Flutter en affichant
  // le widget racine PeopleoApp.
  //
  // On lui transmet :
  // - repository : le système utilisé pour accéder aux données.
  // - requiresLogin : indique si l'authentification est nécessaire.
  runApp(
    PeopleoApp(
      repository: config.repository,
      requiresLogin: config.requiresLogin,
    ),
  );
}
