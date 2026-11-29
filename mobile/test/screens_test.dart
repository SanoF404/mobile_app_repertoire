import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:repertoire_app/l10n/app_localizations_fr.dart';
import 'package:repertoire_app/providers/contacts_model.dart';
import 'package:repertoire_app/screens/add_contact_screen.dart';
import 'package:repertoire_app/screens/home_screen.dart';
import 'package:repertoire_app/screens/login_screen.dart';
import 'package:repertoire_app/services/auth_service.dart';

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
      await tester.pumpWidget(
        testApp(const HomeScreen(), MemoryRepository([])),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Aucun contact. Ajoutez votre premier contact.'),
        findsOneWidget,
      );
    });

    testWidgets('erreur réseau : message et bouton Réessayer', (tester) async {
      await tester.pumpWidget(testApp(const HomeScreen(), RepoKO()));
      await tester.pumpAndSettle();
      expect(
        find.text('Serveur injoignable. Vérifiez votre connexion.'),
        findsOneWidget,
      );
      expect(find.text('Réessayer'), findsOneWidget);
    });

    testWidgets('recherche : filtre la liste', (tester) async {
      await tester.pumpWidget(testApp(const HomeScreen(), MemoryRepository()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'leila');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('Sami Trabelsi'), findsNothing);
      expect(find.text('Leila Gharbi'), findsOneWidget);
    });

    testWidgets(
      'déconnexion révoque le serveur, vide le modèle et revient au login',
      (tester) async {
        AuthService.logoutOverrideForTesting = (revokeRemote) async {
          expect(revokeRemote, isTrue);
          return true;
        };
        addTearDown(() => AuthService.logoutOverrideForTesting = null);
        await tester.pumpWidget(
          testApp(const HomeScreen(), MemoryRepository()),
        );
        await tester.pumpAndSettle();
        final model = tester
            .element(find.byType(HomeScreen))
            .read<ContactsModel>();

        await tester.tap(find.byTooltip('Se déconnecter'));
        await tester.pumpAndSettle();

        expect(model.items, isEmpty);
        expect(find.text('login-screen'), findsOneWidget);
      },
    );

    testWidgets('déconnexion locale n’affiche pas de bouton réseau', (
      tester,
    ) async {
      var called = false;
      AuthService.logoutOverrideForTesting = (_) async {
        called = true;
        return true;
      };
      addTearDown(() => AuthService.logoutOverrideForTesting = null);
      await tester.pumpWidget(
        testApp(const HomeScreen(canLogout: false), MemoryRepository()),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('Se déconnecter'), findsNothing);
      expect(called, isFalse);
    });

    testWidgets(
      'échec de révocation : vide les contacts et avertit sans claim erroné',
      (tester) async {
        AuthService.logoutOverrideForTesting = (_) async => false;
        addTearDown(() => AuthService.logoutOverrideForTesting = null);
        await tester.pumpWidget(
          testApp(const HomeScreen(), MemoryRepository()),
        );
        await tester.pumpAndSettle();
        final model = tester
            .element(find.byType(HomeScreen))
            .read<ContactsModel>();

        await tester.tap(find.byTooltip('Se déconnecter'));
        await tester.pumpAndSettle();

        expect(model.items, isEmpty);
        expect(find.text('login-screen'), findsOneWidget);
        expect(
          find.text(AppLocalizationsFr().logoutServerNotConfirmed),
          findsOneWidget,
        );
      },
    );
  });

  testWidgets('arabe : textes traduits et mise en page de droite à gauche', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        const HomeScreen(),
        MemoryRepository(),
        locale: const Locale('ar'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('جهات الاتصال'), findsOneWidget);
    final context = tester.element(find.byType(HomeScreen));
    expect(Directionality.of(context), TextDirection.rtl);
  });

  testWidgets('détail puis modification : le formulaire est prérempli', (
    tester,
  ) async {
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
    await tester.pumpWidget(
      testApp(const AddContactScreen(), MemoryRepository()),
    );
    await tester.tap(find.text('Enregistrer'));
    await tester.pump();
    expect(find.text('Obligatoire'), findsNWidgets(2)); // prénom et nom
    expect(find.text('Numéro invalide'), findsOneWidget);
  });

  testWidgets('connexion : affiche l\'action et valide les champs', (
    tester,
  ) async {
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
