import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repertoire_app/screens/add_contact_screen.dart';
import 'package:repertoire_app/screens/home_screen.dart';
import 'package:repertoire_app/screens/login_screen.dart';

import 'helpers.dart';

void main() {
  group('HomeScreen : trois états', () {
    testWidgets('liste : affiche les contacts', (tester) async {
      await tester.pumpWidget(testApp(const HomeScreen(), MemoryRepository()));
      await tester.pumpAndSettle();
      expect(find.text('Sami Trabelsi'), findsOneWidget);
      expect(find.text('Leila Gharbi'), findsOneWidget);
    });

    testWidgets('vide : message d\'invitation', (tester) async {
      await tester.pumpWidget(testApp(const HomeScreen(), MemoryRepository([])));
      await tester.pumpAndSettle();
      expect(find.text('Aucun contact. Ajoutez votre premier contact.'), findsOneWidget);
    });

    testWidgets('erreur réseau : message et bouton Réessayer', (tester) async {
      await tester.pumpWidget(testApp(const HomeScreen(), RepoKO()));
      await tester.pumpAndSettle();
      expect(find.text('Serveur injoignable. Vérifiez votre connexion.'), findsOneWidget);
      expect(find.text('Réessayer'), findsOneWidget);
    });

    testWidgets('recherche : filtre la liste', (tester) async {
      await tester.pumpWidget(testApp(const HomeScreen(), MemoryRepository()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'leila');
      await tester.pump();
      expect(find.text('Sami Trabelsi'), findsNothing);
      expect(find.text('Leila Gharbi'), findsOneWidget);
    });
  });

  testWidgets('arabe : textes traduits et mise en page de droite à gauche', (tester) async {
    await tester.pumpWidget(
      testApp(const HomeScreen(), MemoryRepository(), locale: const Locale('ar')),
    );
    await tester.pumpAndSettle();
    expect(find.text('جهات الاتصال'), findsOneWidget);
    final context = tester.element(find.byType(HomeScreen));
    expect(Directionality.of(context), TextDirection.rtl);
  });

  testWidgets('détail puis modification : le formulaire est prérempli', (tester) async {
    await tester.pumpWidget(testApp(const HomeScreen(), MemoryRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sami Trabelsi'));
    await tester.pumpAndSettle();
    expect(find.text('Détail'), findsOneWidget);

    await tester.tap(find.text('Modifier'));
    await tester.pumpAndSettle();
    expect(find.text('Modifier le contact'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Sami'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '98 123 456'), findsOneWidget);
  });

  testWidgets('formulaire d\'ajout : champs vides refusés', (tester) async {
    await tester.pumpWidget(testApp(const AddContactScreen(), MemoryRepository()));
    await tester.tap(find.text('Enregistrer'));
    await tester.pump();
    expect(find.text('Obligatoire'), findsNWidgets(2)); // prénom et nom
    expect(find.text('Numéro invalide'), findsOneWidget);
  });

  testWidgets('connexion : affiche l\'action et valide les champs', (tester) async {
    await tester.pumpWidget(testApp(const LoginScreen(), MemoryRepository()));
    expect(find.text('Bienvenue'), findsOneWidget);
    final signIn = find.text('Se connecter');
    expect(signIn, findsOneWidget);
    await tester.ensureVisible(signIn);
    await tester.tap(signIn);
    await tester.pump();
    expect(find.text('Remplissez les deux champs.'), findsOneWidget);
  });
}
