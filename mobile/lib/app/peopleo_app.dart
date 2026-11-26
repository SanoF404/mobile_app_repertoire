import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/contacts_model.dart';
import '../providers/locale_model.dart';
import '../routes/app_routes.dart';
import '../routes/route_names.dart';
import '../services/auth_service.dart';
import '../services/contact_repository.dart';
import '../theme/app_theme.dart';

class PeopleoApp extends StatelessWidget {
  const PeopleoApp({
    super.key,
    required this.repository,
    this.requiresLogin = true,
  });

  /// Dépôt injecté : le reste de l'application ne sait pas s'il est
  /// local (SQLite) ou distant (REST).
  final ContactRepository repository;
  final bool requiresLogin;

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider<ContactRepository>.value(value: repository),
      ChangeNotifierProvider(
        create: (context) => ContactsModel(context.read<ContactRepository>()),
      ),
      ChangeNotifierProvider(create: (_) => LocaleModel()),
    ],
    child: Consumer<LocaleModel>(
      builder: (context, locale, _) => MaterialApp(
        navigatorKey: AuthService.navigatorKey,
        debugShowCheckedModeBanner: false,
        title: 'Peopleo',
        theme: AppTheme.light,
        locale: locale.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        initialRoute: RouteNames.root,
        routes: AppRoutes.build(requiresLogin: requiresLogin),
      ),
    ),
  );
}
