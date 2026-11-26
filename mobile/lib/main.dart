import 'package:flutter/widgets.dart';

import 'app/peopleo_app.dart';
import 'app/repository_config.dart';

/// Point d'entrée : choisit le dépôt (SQLite ou REST) puis lance l'application.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = await RepositoryConfig.load();
  runApp(
    PeopleoApp(
      repository: config.repository,
      requiresLogin: config.requiresLogin,
    ),
  );
}
