import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repertoire_app/models/contact.dart';
import 'package:repertoire_app/widgets/contact_card.dart';

void main() {
  testWidgets('ContactCard affiche le nom complet et le téléphone', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ContactCard(
            contact: Contact(nom: 'Trabelsi', prenom: 'Sami', telephone: '98123456'),
          ),
        ),
      ),
    );
    expect(find.text('Sami Trabelsi'), findsOneWidget);
    expect(find.text('98123456'), findsOneWidget);
    expect(find.text('S'), findsOneWidget);
  });
}
