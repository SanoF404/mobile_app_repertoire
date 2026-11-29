import 'package:flutter_test/flutter_test.dart';
import 'package:repertoire_app/models/contact.dart';
import 'package:repertoire_app/models/contact_validator.dart';

void main() {
  test('Contact : conversion JSON aller-retour', () {
    final contact = Contact.fromJson({
      'id': 7,
      'nom': 'Trabelsi',
      'prenom': 'Sami',
      'telephone': '98123456',
    });
    expect(contact.nomComplet, 'Sami Trabelsi');
    expect(contact.toJson(), {
      'id': 7,
      'nom': 'Trabelsi',
      'prenom': 'Sami',
      'telephone': '98123456',
    });
  });

  test('Contact : copyWith change seulement les champs donnés', () {
    const contact = Contact(nom: 'Ali', prenom: 'Sami', telephone: '98123456');
    final saved = contact.copyWith(id: 5);
    expect(saved.id, 5);
    expect(saved.nom, 'Ali');
    expect(saved.telephone, '98123456');
  });

  test('validateTelephone : numéro valide', () {
    expect(validateTelephone('98123456'), isNull);
    expect(validateTelephone('98 123 456'), isNull);
    expect(validateTelephone('+216 98 123 456'), isNull);
  });

  test('validateTelephone : trop court', () {
    expect(validateTelephone('981'), 'Numéro invalide');
  });

  test('validateTelephone : refuse les signes sans chiffre', () {
    expect(validateTelephone('------'), isNotNull);
    expect(validateTelephone('+ ---'), isNotNull);
  });

  test('validateContact : limite les noms à 80 caractères', () {
    expect(validateContactName('a' * 80), isNull);
    expect(validateContactName('a' * 81), ContactValidationIssue.nameTooLong);
  });

  test('validateTelephone : lettres refusées', () {
    expect(validateTelephone('98a23456'), 'Numéro invalide');
  });

  test('normaliserTelephone garde seulement les chiffres', () {
    expect(normaliserTelephone('+98-123 456'), '98123456');
  });

  test('validateRequis refuse les champs vides', () {
    expect(validateRequis('  '), 'Obligatoire');
    expect(validateRequis(null), 'Obligatoire');
    expect(validateRequis('Ali'), isNull);
  });
}
