import 'package:flutter/material.dart';

// Permet d'utiliser les traductions et les paramètres régionaux
// fournis par Flutter.
import 'package:flutter_localizations/flutter_localizations.dart';

// Bibliothèque Provider : permet de partager des données
// et des états entre plusieurs widgets.
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/contacts_model.dart';
import '../providers/locale_model.dart';
import '../routes/app_routes.dart';
import '../routes/route_names.dart';
import '../services/auth_service.dart';
import '../services/contact_repository.dart';
import '../theme/app_theme.dart';

/// Widget principal de l'application Peopleo.
///
/// Il configure les services partagés, les gestionnaires d'état,
/// la navigation, les langues et le thème graphique.
class PeopleoApp extends StatelessWidget {
  /// Constructeur du widget principal.
  ///
  /// repository : système d'accès aux données (SQLite ou REST).
  /// requiresLogin : indique si l'utilisateur doit se connecter.
  const PeopleoApp({
    super.key,
    required this.repository,
    this.requiresLogin = true,
  });

  /// Repository injecté depuis RepositoryConfig.
  ///
  /// L'application utilise cette abstraction sans avoir besoin
  /// de connaître le type de stockage réellement utilisé.
  final ContactRepository repository;

  /// Détermine si l'authentification est obligatoire.
  final bool requiresLogin;

  @override
  Widget build(BuildContext context) => MultiProvider(
    // MultiProvider permet de partager plusieurs objets
    // avec les widgets descendants de l'application.
    providers: [
      // Rend le repository accessible dans toute l'application.
      // La méthode value permet de fournir une instance déjà créée.
      Provider<ContactRepository>.value(value: repository),

      // Crée le gestionnaire des contacts.
      // ContactsModel récupère le repository depuis Provider.
      //
      // ChangeNotifierProvider permet de notifier les widgets
      // lorsqu'une modification de l'état des contacts survient.
      ChangeNotifierProvider(
        create: (context) => ContactsModel(context.read<ContactRepository>()),
      ),

      // Crée le gestionnaire de langue.
      // Il permet de changer la langue de l'application.
      ChangeNotifierProvider(create: (_) => LocaleModel()),
    ],

    // Consumer écoute les changements du LocaleModel.
    // Lorsqu'une langue change, son builder reconstruit MaterialApp.
    child: Consumer<LocaleModel>(
      builder: (context, locale, _) => MaterialApp(
        // Clé globale permettant de gérer la navigation
        // depuis le service d'authentification.
        navigatorKey: AuthService.navigatorKey,

        // Désactive la bannière DEBUG en haut à droite.
        debugShowCheckedModeBanner: false,

        // Nom de l'application.
        title: 'Peopleo',

        // Applique le thème graphique clair défini dans AppTheme.
        theme: AppTheme.light,

        // Définit la langue actuellement sélectionnée.
        locale: locale.locale,

        // Liste les langues prises en charge par l'application.
        supportedLocales: AppLocalizations.supportedLocales,

        // Fournit les systèmes de traduction et les traductions
        // des composants Flutter dans les langues disponibles.
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],

        // Définit la première route affichée au démarrage.
        initialRoute: RouteNames.root,

        // Enregistre toutes les routes de navigation.
        // Le paramètre requiresLogin permet d'adapter les routes
        // selon le mode d'authentification choisi.
        routes: AppRoutes.build(requiresLogin: requiresLogin),
      ),
    ),
  );
}
