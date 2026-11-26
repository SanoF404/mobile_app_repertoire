import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:repertoire_app/l10n/app_localizations.dart';
import 'package:repertoire_app/models/contact.dart';
import 'package:repertoire_app/providers/contacts_model.dart';
import 'package:repertoire_app/providers/locale_model.dart';
import 'package:repertoire_app/routes/route_names.dart';
import 'package:repertoire_app/screens/add_contact_screen.dart';
import 'package:repertoire_app/screens/detail_screen.dart';
import 'package:repertoire_app/services/contact_repository.dart';
import 'package:repertoire_app/services/exceptions.dart';

/// Faux dépôt en mémoire : aucun réseau ni base de données.
class MemoryRepository implements ContactRepository {
  MemoryRepository([List<Contact>? seed])
    : data =
          seed ??
          [
            const Contact(
              id: 1,
              nom: 'Trabelsi',
              prenom: 'Sami',
              telephone: '98 123 456',
            ),
            const Contact(
              id: 2,
              nom: 'Gharbi',
              prenom: 'Leila',
              telephone: '22-456-789',
            ),
          ];

  final List<Contact> data;
  int _next = 100;

  @override
  Future<List<Contact>> lister() async => List.of(data);

  @override
  Future<Contact> ajouter(Contact contact) async {
    final saved = contact.copyWith(id: _next++);
    data.add(saved);
    return saved;
  }

  @override
  Future<Contact> modifier(Contact contact) async {
    final index = data.indexWhere((item) => item.id == contact.id);
    data[index] = contact;
    return contact;
  }

  @override
  Future<void> supprimer(int id) async =>
      data.removeWhere((item) => item.id == id);
}

/// Faux dépôt en échec : simule un réseau coupé.
class RepoKO implements ContactRepository {
  @override
  Future<List<Contact>> lister() async => throw ServerUnreachableException();

  @override
  Future<Contact> ajouter(Contact contact) async =>
      throw ServerUnreachableException();

  @override
  Future<Contact> modifier(Contact contact) async =>
      throw ServerUnreachableException();

  @override
  Future<void> supprimer(int id) async => throw ServerUnreachableException();
}

/// Monte un écran avec les providers, les traductions et les routes de l'app.
Widget testApp(
  Widget home,
  ContactRepository repo, {
  Locale locale = const Locale('fr'),
}) => MultiProvider(
  providers: [
    Provider<ContactRepository>.value(value: repo),
    ChangeNotifierProvider(
      create: (context) => ContactsModel(context.read<ContactRepository>()),
    ),
    ChangeNotifierProvider(create: (_) => LocaleModel()),
  ],
  child: MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: home,
    routes: {
      RouteNames.addContact: (_) => const AddContactScreen(),
      RouteNames.detail: (_) => const DetailScreen(),
    },
  ),
);
